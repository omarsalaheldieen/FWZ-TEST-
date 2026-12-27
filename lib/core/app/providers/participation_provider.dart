import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fwz/core/app/event_scope.dart';
import 'package:fwz/core/app/providers/activations_provider.dart';
import 'package:fwz/core/app/providers/event_provider.dart';
import 'package:fwz/core/app/providers/settings_provider.dart';
import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/realtime/realtime_constants.dart';
import 'package:fwz/core/realtime/socket_service.dart';
import 'package:fwz/core/security/secure_storage_service.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/app_review/app_review_service.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:fwz/core/services/queue_surface/queue_live_surface.dart';
import 'package:fwz/data/models/activation/activation_model.dart';
import 'package:fwz/data/models/participation/participation_model.dart';
import 'package:fwz/data/repositories/participation_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Active queue participations of the selected event, keyed by
/// activation id (`GET /participations/me?eventId=`).
class ParticipationProvider extends ChangeNotifier {
  ParticipationProvider._() {
    _wireSocket();
  }
  static final ParticipationProvider instance = ParticipationProvider._();

  /// ANSI-magenta log tag.
  static const _tag = '\x1B[35m[ParticipationProvider]\x1B[0m';

  final ParticipationRepository _repo = ParticipationRepository.instance;
  final SocketService _socket = SocketService.instance;

  StreamSubscription<Map<String, dynamic>>? _participationSub;
  StreamSubscription<void>? _connectedSub;

  /// Event the participations belong to (follows [EventScope]).
  String? _eventId;

  /// Drops responses that belong to an older event.
  int _generation = 0;

  String? get _currentEventId =>
      _eventId ?? EventScope.eventId ?? EventProvider.instance.event?.id;

  /// How long a WIN/LOSE/DRAW result stays on the live surfaces.
  static const _completedSurfaceGrace = Duration(seconds: 5);

  // State
  /// Active (QUEUED/WAITING_AREA/PLAYING) participations by activation id.
  final Map<String, ParticipationModel> _activeByActivation = {};

  /// All active participations, most recently joined last.
  List<ParticipationModel> get activeParticipations =>
      List.unmodifiable(_activeByActivation.values);

  /// The active participation for [activationId], or null if not joined
  /// there.
  ParticipationModel? activeFor(String activationId) =>
      _activeByActivation[activationId];

  bool get hasActive => _activeByActivation.isNotEmpty;

  /// Max from the last PARTICIPATION_MAX_QUEUES_REACHED (`details.max`).
  int? _learnedMaxQueues;

  /// Max simultaneous queues: the event setting, else the max the server
  /// last reported; null = unknown (Join stays enabled, the server decides).
  int? get maxActiveQueues =>
      SettingsProvider.instance.maxActivePerUser ?? _learnedMaxQueues;

  /// True when joining one more activation would go over the max.
  bool get isAtQueueLimit {
    final max = maxActiveQueues;
    return max != null && _activeByActivation.length >= max;
  }

  /// True while any participation is called up (waiting area), not queued.
  bool get hasCalled => _activeByActivation.values.any(
    (p) => p.status == ParticipationStatus.waitingArea,
  );

  /// Cooldown deadlines by activation id; kept after the entry is cleared.
  final Map<String, DateTime> _cooldownUntil = {};

  /// The cooldown deadline for [activationId], or null if none / expired.
  DateTime? cooldownUntilFor(String activationId) {
    final until = _cooldownUntil[activationId];
    if (until == null) return null;
    if (until.isBefore(DateTime.now())) {
      _cooldownUntil.remove(activationId);
      return null;
    }
    return until;
  }

  /// True if [activationId] is currently cooling down (can't be re-joined).
  bool isCoolingDown(String activationId) =>
      cooldownUntilFor(activationId) != null;

  /// Activations with a join/leave in flight (per activation, not global).
  final Set<String> _actingActivationIds = {};

  /// True while ANY join()/leave() is in flight, for any activation.
  bool get isActing => _actingActivationIds.isNotEmpty;

  /// True while join/leave is in flight for [activationId] (per-card spinner).
  bool isActingFor(String activationId) =>
      _actingActivationIds.contains(activationId);

  bool isActiveFor(String activationId) =>
      _activeByActivation.containsKey(activationId);

  /// Whether [activationId] is PLAYING (the server rejects leaving then).
  bool isPlayingFor(String activationId) =>
      _activeByActivation[activationId]?.status == ParticipationStatus.playing;

  /// Records a cooldown for an activation if the participation carries a
  /// future cooldownEndsAt. Called wherever a participation is observed.
  void _captureCooldown(ParticipationModel p) {
    final until = p.cooldownEndsAt;
    if (until != null && until.isAfter(DateTime.now())) {
      _cooldownUntil[p.activationId] = until;
    }
  }

  /// The cached activation from ActivationsProvider (authoritative
  /// image/name), or null if not loaded yet; never fetches.
  ActivationModel? _findAuthoritativeActivation(String activationId) {
    for (final a in ActivationsProvider.instance.activations) {
      if (a.id == activationId) return a;
    }
    return null;
  }

  /// Single write path for the active map; returns true for a new entry.
  /// Image/name priority: ActivationsProvider > cached entry > fresh DTO.
  bool _setActive(ParticipationModel p) {
    final existing = _activeByActivation[p.activationId];
    final firstTime = existing == null;
    var merged = p.preferExistingSummary(existing);
    final authoritative = _findAuthoritativeActivation(p.activationId);
    if (authoritative != null) {
      merged = merged.withAuthoritativeActivation(
        name: authoritative.name,
        image: authoritative.displayImage,
      );
    }
    _activeByActivation[p.activationId] = merged;
    return firstTime;
  }

  // Socket wiring: queue events are applied from their payload, never
  // refetched. Queue number, timestamps and cooldown come from REST only
  // (restore, resume, reconnect, pull-to-refresh, join/leave).
  void _wireSocket() {
    _participationSub = _socket.participationUpdated.listen((payload) {
      final participationId = payload['participationId'];
      // The payload is keyed by participationId, not activationId.
      String? activationId;
      for (final p in _activeByActivation.values) {
        if (p.id == participationId) {
          activationId = p.activationId;
          break;
        }
      }
      if (activationId == null) return;

      // Patch that activation only (instant UI + surface).
      final current = _activeByActivation[activationId]!;
      final patched = current.patchFromSocket(payload);
      _setActive(patched);

      if (ParticipationStatus.isTerminal(patched.status)) {
        // Terminal: render the final state once, then clear this activation.
        notifyListeners();
        if (patched.status == ParticipationStatus.completed) {
          // Render the result on the surfaces, keep it for the grace period,
          // then clear. The cooldown is picked up by the next REST load.
          unawaited(QueueLiveSurface.instance.sync(activeParticipations));
          _removeActive(activationId, syncDelay: _completedSurfaceGrace);
        } else {
          _removeActive(activationId);
        }
        return;
      }

      // Still active: the patch is the update (no refetch).
      unawaited(QueueLiveSurface.instance.sync(activeParticipations));
      notifyListeners();
    });

    _connectedSub = _socket.connected.listen((_) {
      // Reconnect: rooms are re-joined already; refetch what we missed.
      if (_activeByActivation.isNotEmpty) unawaited(reconcile());
    });
  }

  // Event scope
  /// Called by EventScope when the selected event changes: drops the old
  /// event's queues (and their rooms), then restores the new event's.
  void scopeToEvent(String eventId) {
    if (eventId == _eventId) return;
    final hadEvent = _eventId != null;
    _eventId = eventId;
    if (hadEvent) _clearActive();
    unawaited(restoreActive());
  }

  // Public API
  /// Restores every active participation of the selected event; no-op for
  /// guests. Overlapping calls for one event share one request.
  Future<void> restoreActive() {
    final key = _currentEventId;
    final inFlight = _restoreInFlight;
    if (inFlight != null && key == _restoreInFlightEventId) return inFlight;
    _restoreInFlightEventId = key;
    final future = _restoreActive();
    _restoreInFlight = future;
    return future.whenComplete(() {
      if (identical(_restoreInFlight, future)) _restoreInFlight = null;
    });
  }

  Future<void>? _restoreInFlight;
  String? _restoreInFlightEventId;

  Future<void> _restoreActive() async {
    if (!await _hasSession()) return;
    final eventId = _currentEventId;
    if (eventId == null) return;
    final generation = _generation;
    try {
      final all = await _repo.getMyParticipations(eventId: eventId);
      if (generation != _generation) return;
      for (final p in all) {
        // Keep cooldowns of finished entries across restarts.
        _captureCooldown(p);
        // Rooms are ref-counted: enter only for a new entry, so repeated
        // restores (resume, event switch) don't stack subscriptions.
        if (p.isActive && _setActive(p)) {
          _socket.enterRoom(RealtimeRooms.activation(p.activationId));
        }
      }
      unawaited(QueueLiveSurface.instance.sync(activeParticipations));
      notifyListeners();
    } catch (e, st) {
      log.error('$_tag restore failed', e, st);
      // Non-fatal: the user can still join manually.
    }
  }

  /// Drops the saved My Queues history of [eventId]'s event only.
  void _forgetSaved(String eventId) => unawaited(
    ApiCache.instance.forgetPath(
      ApiEndpoints.myParticipations,
      eventId: EventScope.eventOr(eventId),
    ),
  );

  /// Pull-to-refresh: full reconcile (adds, updates and removes).
  Future<void> reload() => _refetchAllTruth();

  /// Full reconcile for resume and reconnect; when both fire together for one
  /// event they share one request.
  Future<void> reconcile() {
    final key = _currentEventId;
    final inFlight = _reconcileInFlight;
    if (inFlight != null && key == _reconcileInFlightEventId) return inFlight;
    _reconcileInFlightEventId = key;
    // Resume / reconnect: updates may have been missed — always the server.
    final future = _refetchAllTruth(live: true);
    _reconcileInFlight = future;
    return future.whenComplete(() {
      if (identical(_reconcileInFlight, future)) _reconcileInFlight = null;
    });
  }

  Future<void>? _reconcileInFlight;
  String? _reconcileInFlightEventId;

  /// POST join. Returns null on success, or the error to surface.
  /// [activationName]/[activationThumbnail] fill the first surface render.
  Future<Object?> join(
    String activationId, {
    String? activationName,
    String? activationThumbnail,
  }) async {
    if (_actingActivationIds.contains(activationId)) return null;
    if (isActiveFor(activationId)) return StateError('already-active-here');
    if (isCoolingDown(activationId)) return StateError('cooling-down');
    if (isAtQueueLimit) return StateError('max-queues-reached');
    _actingActivationIds.add(activationId);
    notifyListeners();
    try {
      final participation = await _repo.join(activationId);
      log.info(
        '$_tag joined — id=${participation.id} activation=$activationId '
        'status=${participation.status} queue=#${participation.queueNumber}',
      );
      unawaited(
        AnalyticsService.logActivationJoined(activationId: activationId),
      );
      unawaited(AppReviewService.maybeRequestReview());
      // Enrich with the caller's known branding if the response lacked it.
      final enriched = participation.withActivationSummary(
        name: activationName,
        thumbnail: activationThumbnail,
      );
      _addActive(enriched);
      // The My Queues history gained an entry: drop its event's saved copy.
      _forgetSaved(enriched.eventId);
      return null;
    } catch (e, st) {
      log.error('$_tag join failed', e, st);
      _learnMaxQueues(e);
      return e;
    } finally {
      _actingActivationIds.remove(activationId);
      notifyListeners();
    }
  }

  /// POST leave for the active participation on [activationId]. Every
  /// other active participation (if any) is untouched.
  Future<Object?> leave(String activationId) async {
    final current = _activeByActivation[activationId];
    if (current == null) return null;
    if (_actingActivationIds.contains(activationId)) return null;
    // The server rejects leaving while PLAYING.
    if (current.status == ParticipationStatus.playing) {
      return StateError('cannot-leave-while-playing');
    }
    _actingActivationIds.add(activationId);
    notifyListeners();
    try {
      await _repo.leave(current.id);
      _removeActive(activationId);
      _forgetSaved(current.eventId);
      unawaited(AnalyticsService.logActivationLeft(activationId: activationId));
      return null;
    } catch (e, st) {
      log.error('$_tag leave failed', e, st);
      // Likely stale state: refetch to resync, then surface the error.
      unawaited(_refetchAllTruth());
      return e;
    } finally {
      _actingActivationIds.remove(activationId);
      notifyListeners();
    }
  }

  /// Sign-out teardown (AppStateProvider.signOut) — local only, no REST.
  void reset() => _clearActive();

  /// Leaves every activation room and clears the active map; in-flight
  /// fetches are dropped.
  void _clearActive() {
    _generation++;
    // A restore in flight is now stale (sign-out / event switch): the next
    // restoreActive must start a fresh one, not join it.
    _restoreInFlight = null;
    _reconcileInFlight = null;
    for (final activationId in _activeByActivation.keys.toList()) {
      _socket.leaveRoom(RealtimeRooms.activation(activationId));
    }
    _activeByActivation.clear();
    _actingActivationIds.clear();
    _learnedMaxQueues = null;
    unawaited(QueueLiveSurface.instance.sync(const []));
    notifyListeners();
  }

  // Internal
  /// Keeps `details.max` of a PARTICIPATION_MAX_QUEUES_REACHED failure.
  void _learnMaxQueues(Object error) {
    final appError = error is DioException && error.error is AppError
        ? error.error as AppError
        : null;
    if (appError?.code != AppErrorCode.participationMaxQueuesReached) return;
    final max = appError!.details?['max'];
    if (max is num && max > 0) _learnedMaxQueues = max.toInt();
  }

  void _addActive(ParticipationModel p) {
    final firstTime = _setActive(p);
    if (firstTime) {
      _socket.enterRoom(RealtimeRooms.activation(p.activationId));
    }
    // Live surfaces mirror the full set.
    unawaited(QueueLiveSurface.instance.sync(activeParticipations));
    notifyListeners();
  }

  void _removeActive(
    String activationId, {
    Duration syncDelay = Duration.zero,
  }) {
    if (_activeByActivation.remove(activationId) != null) {
      _socket.leaveRoom(RealtimeRooms.activation(activationId));
    }
    if (syncDelay == Duration.zero) {
      unawaited(QueueLiveSurface.instance.sync(activeParticipations));
    } else {
      // Read at fire time so the surface reflects what is still active.
      Future.delayed(syncDelay, () {
        unawaited(QueueLiveSurface.instance.sync(activeParticipations));
      });
    }
    notifyListeners();
  }

  /// GET /participations/me is per user: never called without a token
  /// (guests browse activations on the public catalog).
  Future<bool> _hasSession() async {
    final token = await SecureStorageService.getAccessToken();
    return token != null && token.isNotEmpty;
  }

  /// REST refetch of the event's participations; reconciles the whole map.
  Future<void> _refetchAllTruth({bool live = false}) async {
    if (!await _hasSession()) return;
    final eventId = _currentEventId;
    if (eventId == null) return;
    final generation = _generation;
    try {
      final all = await _repo.getMyParticipations(eventId: eventId, live: live);
      if (generation != _generation) return;
      final stillActive = <String>{};
      for (final p in all) {
        _captureCooldown(p);
        if (p.isActive) {
          stillActive.add(p.activationId);
          final firstTime = _setActive(p);
          if (firstTime) {
            _socket.enterRoom(RealtimeRooms.activation(p.activationId));
          }
        }
      }
      // Ended on the server: leave the room and clear.
      final goneNow = _activeByActivation.keys
          .where((id) => !stillActive.contains(id))
          .toList();
      for (final id in goneNow) {
        _activeByActivation.remove(id);
        _socket.leaveRoom(RealtimeRooms.activation(id));
      }
      log.info(
        '$_tag truth refetched — ${stillActive.length} active '
        '(${goneNow.length} ended)',
      );
      unawaited(QueueLiveSurface.instance.sync(activeParticipations));
      notifyListeners();
    } catch (e, st) {
      log.error('$_tag refetch failed', e, st);
    }
  }

  @override
  void dispose() {
    _participationSub?.cancel();
    _connectedSub?.cancel();
    super.dispose();
  }
}
