import 'dart:async';

import 'package:fwz/core/app/event_scope.dart';
import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/mixins/event_catalog_load.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/realtime/socket_service.dart';
import 'package:fwz/core/security/secure_storage_service.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/core/utils/app_l10n.dart';
import 'package:fwz/data/models/participation/participation_model.dart';
import 'package:fwz/data/repositories/participation_repository.dart';
import 'package:material_ui/material_ui.dart';

/// The user's queue history in the selected event (My Queues tab,
/// `GET /participations/me?eventId=`).
class MyQueuesProvider extends ChangeNotifier
    with EventCatalogLoad<List<ParticipationModel>> {
  MyQueuesProvider._() {
    _wireSocket();
  }
  static final MyQueuesProvider instance = MyQueuesProvider._();

  final SocketService _socket = SocketService.instance;
  StreamSubscription<Map<String, dynamic>>? _participationSub;

  @override
  bool get hasData => catalogLoaded || _noSession;

  // Data
  final List<ParticipationModel> _all = [];

  List<ParticipationModel> get all => List.unmodifiable(_all);

  final ParticipationRepository _repo = ParticipationRepository.instance;

  /// No account: the history settles empty without a request. Apart from
  /// [catalogLoaded] so the next [load] after sign-in still fetches.
  bool _noSession = false;

  /// Event the history belongs to (follows [EventScope]).
  String? _eventId;

  /// Called by EventScope when the selected event changes: drops the old
  /// event's history and refetches if the tab was opened.
  void scopeToEvent(String eventId) {
    if (eventId == _eventId) return;
    _eventId = eventId;
    reset();
    if (isInUse) unawaited(loadCatalog());
  }

  /// Drops the active entry for [activationId] after Leave; no network call.
  void removeLocally(String activationId) {
    final before = _all.length;
    _all.removeWhere(
      (p) =>
          p.activationId == activationId &&
          (p.status == ParticipationStatus.queued ||
              p.status == ParticipationStatus.waitingArea),
    );
    if (_all.length != before) {
      _forgetSaved();
      notifyListeners();
    }
  }

  /// The history changed in memory: the saved copy must not bring the old
  /// state back on the next open.
  void _forgetSaved() => unawaited(
    ApiCache.instance.forgetPath(
      ApiEndpoints.myParticipations,
      eventId: _eventId ?? EventScope.requestEventId,
    ),
  );

  // Socket wiring: participation.updated patches the matching entry from
  // its payload, never a refetch (pull-to-refresh / reopen reload history).
  void _wireSocket() {
    _participationSub = _socket.participationUpdated.listen((payload) {
      if (!catalogLoaded) return;
      final participationId = payload['participationId'];
      final index = _all.indexWhere((p) => p.id == participationId);
      if (index == -1) return;
      _all[index] = _all[index].patchFromSocket(payload);
      _forgetSaved();
      notifyListeners();
    });
  }

  // Catalog load
  @override
  String get catalogTag => '[MyQueuesProvider]';

  @override
  String get catalogErrorMessage => appL10n().myQueuesLoadFailed;

  @override
  bool get keepsLoadedOnFailure => false;

  /// Per-user history: nothing to fetch without a session.
  @override
  Future<bool> prepareCatalogLoad() async {
    if (!await _hasSession()) {
      _noSession = true;
      notifyListeners();
      return false;
    }
    _noSession = false;
    return true;
  }

  @override
  String? resolveCatalogEventId() => _eventId ?? EventScope.requestEventId;

  @override
  Future<Cached<List<ParticipationModel>>?> peekCatalog(String eventId) =>
      _repo.peekMyQueues(eventId: eventId);

  @override
  Cached<List<ParticipationModel>>? peekCatalogSync(String eventId) =>
      _repo.peekMyQueuesSync(eventId: eventId);

  /// Account history: shown only after the session check.
  @override
  bool get syncPeekNeedsSession => true;

  @override
  Future<List<ParticipationModel>> fetchCatalog(
    String eventId, {
    required bool force,
  }) => _repo.getMyQueues(eventId: eventId, force: force);

  @override
  void applyCatalog(List<ParticipationModel> data) => _all
    ..clear()
    ..addAll(data);

  @override
  void clearCatalog() => _all.clear();

  @override
  void onCatalogReset() => _noSession = false;

  static Future<bool> _hasSession() async {
    try {
      final token = await SecureStorageService.getAccessToken();
      return token != null && token.isNotEmpty;
    } catch (e, st) {
      AppLogger().error('[MyQueuesProvider] token read failed', e, st);
      return false;
    }
  }

  @override
  void dispose() {
    _participationSub?.cancel();
    super.dispose();
  }
}
