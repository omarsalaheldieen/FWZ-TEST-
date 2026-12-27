import 'dart:async';

import 'package:fwz/core/app/event_scope.dart';
import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/realtime/socket_service.dart';
import 'package:fwz/core/security/secure_storage_service.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:fwz/data/models/score/score_model.dart';
import 'package:fwz/data/repositories/score_repository.dart';
import 'package:material_ui/material_ui.dart';

/// The signed-in user's points and rank in the selected event
/// (`GET /scores/me?eventId=` + `score.updated`).
class ScoreProvider extends ChangeNotifier {
  ScoreProvider._() {
    _wireSocket();
  }
  static final ScoreProvider instance = ScoreProvider._();

  /// ANSI-yellow log tag.
  static const _tag = '\x1B[33m[ScoreProvider]\x1B[0m';

  final ScoreRepository _repo = ScoreRepository.instance;
  final SocketService _socket = SocketService.instance;

  StreamSubscription<Map<String, dynamic>>? _scoreSub;
  StreamSubscription<void>? _connectedSub;

  // State
  ScoreModel? _score;
  bool _isLoading = false;
  String? _error;

  /// Event the score belongs to (follows [EventScope]).
  String? _eventId;

  /// Drops responses that belong to an older request or event.
  int _generation = 0;

  ScoreModel? get score => _score;
  int get points => _score?.points ?? 0;
  int get rank => _score?.rank ?? 0;
  bool get hasScore => _score != null;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Socket wiring
  void _wireSocket() {
    _scoreSub = _socket.scoreUpdated.listen((payload) {
      // One user has a score per event: apply only the selected event's.
      final payloadEventId = payload['eventId'] as String?;
      final current = _eventId ?? EventScope.eventId;
      if (payloadEventId != null && payloadEventId != current) {
        log.info('$_tag score.updated for $payloadEventId ignored');
        return;
      }
      try {
        // Full state, not a delta: apply directly, no refetch. A REST load
        // in flight would overwrite this newer state.
        _generation++;
        _isLoading = false;
        _score = ScoreModel.fromJson(payload);
        _error = null;
        // The saved copy is older than this state now.
        unawaited(
          ApiCache.instance.forgetPath(
            ApiEndpoints.scoresMe,
            eventId: payloadEventId ?? current,
          ),
        );
        log.info(
          '$_tag score.updated \u2192 points=${_score!.points} '
          'rank=${_score!.rank}',
        );
        notifyListeners();
      } catch (e, st) {
        log.error('$_tag failed to parse score.updated payload', e, st);
      }
    });

    _connectedSub = _socket.connected.listen((_) {
      // Reconnect: refetch once in case an update was missed offline.
      if (_score != null) unawaited(load(live: true));
    });
  }

  // Event scope
  /// Called by EventScope when the selected event changes: drops the old
  /// event's score. Fetching is the caller's call.
  void scopeToEvent(String eventId) {
    if (eventId == _eventId) return;
    _eventId = eventId;
    reset();
  }

  // Public API
  /// GET /scores/me?eventId=; no-op for guests. Overlapping calls share one
  /// request. [live]: after a socket reconnect, skips the 10 s floor.
  Future<void> load({bool live = false}) {
    final key = _eventId ?? EventScope.eventId;
    final inFlight = _loadInFlight;
    if (inFlight != null && key == _loadInFlightEventId) return inFlight;
    _loadInFlightEventId = key;
    final future = _load(live: live);
    _loadInFlight = future;
    return future.whenComplete(() {
      if (identical(_loadInFlight, future)) _loadInFlight = null;
    });
  }

  Future<void>? _loadInFlight;
  String? _loadInFlightEventId;

  Future<void> _load({bool live = false}) async {
    // Scores are per event: nothing to show before one is opened.
    final eventId = _eventId ?? EventScope.eventId;
    if (eventId == null) return;
    // Back on an event whose points are in memory: same frame as the
    // switch. Account-keyed, so a guest never finds another user's.
    if (_score == null) {
      final inMemory = _repo.peekMyScoreSync(eventId: eventId);
      if (inMemory != null) {
        _score = inMemory.data;
        notifyListeners();
      }
    }
    final token = await SecureStorageService.getAccessToken();
    if (token == null || token.isEmpty) {
      // No session: points restored from memory must not stay.
      if (_score != null && eventId == (_eventId ?? EventScope.eventId)) {
        _generation++;
        _score = null;
        notifyListeners();
      }
      return;
    }
    if (eventId != (_eventId ?? EventScope.eventId)) return;
    final generation = ++_generation;
    // Saved points first (instant), then the server's.
    if (_score == null) {
      final saved = await _repo.peekMyScore(eventId: eventId);
      if (generation != _generation) return;
      if (saved != null) _score = saved.data;
    }
    _isLoading = _score == null;
    notifyListeners();
    try {
      final score = await _repo.getMyScore(eventId: eventId, live: live);
      if (generation != _generation) return;
      _score = score;
      _error = null;
    } catch (e, st) {
      if (generation != _generation) return;
      log.error('$_tag load failed', e, st);
      _error = 'load_failed';
      // Non-fatal — stale/placeholder value (if any) stays displayed.
    } finally {
      if (generation == _generation) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Sign-out teardown (AppStateProvider.signOut) — local only, no REST.
  void reset() {
    _generation++;
    _loadInFlight = null;
    _score = null;
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _scoreSub?.cancel();
    _connectedSub?.cancel();
    super.dispose();
  }
}
