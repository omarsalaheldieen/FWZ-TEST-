import 'dart:async';

import 'package:fwz/core/app/event_scope.dart';
import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/realtime/realtime_constants.dart';
import 'package:fwz/core/realtime/socket_service.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:fwz/data/models/leaderboard/leaderboard_model.dart';
import 'package:fwz/data/repositories/leaderboard_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Public leaderboard of the selected event (`me` only when signed in),
/// kept live through its socket room while a screen [watch]es it.
class LeaderboardProvider extends ChangeNotifier {
  LeaderboardProvider._() {
    _wireSocket();
  }
  static final LeaderboardProvider instance = LeaderboardProvider._();

  /// ANSI-green log tag.
  static const _tag = '\x1B[32m[LeaderboardProvider]\x1B[0m';

  final LeaderboardRepository _repo = LeaderboardRepository.instance;
  final SocketService _socket = SocketService.instance;

  StreamSubscription<Map<String, dynamic>>? _leaderboardSub;
  StreamSubscription<void>? _connectedSub;

  // State
  LeaderboardModel? _board;
  bool _isLoading = false;
  bool _hasData = false;
  String? _error;

  /// When [_board] last got real data; drives the "Updated Xm ago" text.
  DateTime? _lastUpdatedAt;

  /// Event the board belongs to (follows [EventScope]).
  String? _eventId;

  /// Screens currently showing the board; the room is held while > 0.
  int _watchers = 0;

  /// Room this provider holds right now, if any.
  String? _room;

  /// Drops responses that belong to an older request or event.
  int _generation = 0;

  /// Event of the REST load in flight, so the page and the home section
  /// mounting together share one request instead of racing two.
  String? _loadingEventId;

  /// Generation of the REST load in flight.
  int? _inFlightGeneration;

  /// The in-flight load a socket payload superseded: its board is dropped,
  /// its `me` is kept (the payload has none).
  int? _meCarrierGeneration;

  LeaderboardModel? get board => _board;
  List<LeaderboardEntryModel> get items => _board?.items ?? const [];
  LeaderboardMeModel? get me => _board?.me;
  bool get isLoading => _isLoading;
  bool get hasData => _hasData;
  String? get error => _error;
  DateTime? get lastUpdatedAt => _lastUpdatedAt;

  /// True while a screen shows the board or it was loaded; such a board is
  /// refetched when the session changes.
  bool get isInUse => _watchers > 0 || _hasData || _isLoading;

  // Socket wiring
  void _wireSocket() {
    _leaderboardSub = _socket.leaderboardUpdated.listen(_applyPayload);

    _connectedSub = _socket.connected.listen((_) {
      // Sign-out drops every room; take ours back on the next connection.
      final room = _room;
      if (room != null && !_socket.holdsRoom(room)) _socket.enterRoom(room);
      // Reconnect: refetch once in case an update was missed offline.
      if (_board != null) unawaited(load(live: true));
    });
  }

  /// Applies a `leaderboard.updated` payload; `me` only comes from REST.
  void _applyPayload(Map<String, dynamic> payload) {
    final payloadEventId = payload['eventId'] as String?;
    if (payloadEventId != null && payloadEventId != _eventId) {
      log.info('$_tag leaderboard.updated for $payloadEventId ignored');
      return;
    }
    final eventDayId =
        payload['eventDayId'] as String? ?? _board?.eventDayId ?? '';
    final itemsJson = payload['items'] as List<dynamic>? ?? const [];
    final items = itemsJson
        .map((e) => LeaderboardEntryModel.fromJson(e as Map<String, dynamic>))
        .toList();
    log.info(
      '$_tag leaderboard.updated \u2192 eventDayId=$eventDayId, '
      '${items.length} items — applying directly, no refetch',
    );
    // A REST load in flight would overwrite this newer state.
    if (_isLoading) _meCarrierGeneration = _inFlightGeneration;
    _generation++;
    _isLoading = false;
    _loadingEventId = null;
    _board = LeaderboardModel(
      eventDayId: eventDayId,
      items: items,
      me: _board?.me ?? const LeaderboardMeModel(points: 0, rank: null),
    );
    _hasData = true;
    _error = null;
    _lastUpdatedAt = DateTime.now();
    // The saved copy is older than this board now.
    unawaited(
      ApiCache.instance.forgetPath(
        ApiEndpoints.scoresLeaderboard,
        eventId: payloadEventId ?? _eventId,
      ),
    );
    notifyListeners();
  }

  // Room subscription
  /// Starts live updates for the selected event; pair 1:1 with [unwatch]
  /// (call it from the consumer's dispose()).
  void watch() {
    _watchers++;
    _syncRoom();
  }

  void unwatch() {
    if (_watchers > 0) _watchers--;
    _syncRoom();
  }

  /// Holds `leaderboard:event:{eventId}` while watched, swapping rooms when
  /// the event changes.
  void _syncRoom() {
    final eventId = _eventId;
    final desired = _watchers > 0 && eventId != null
        ? RealtimeRooms.leaderboardEvent(eventId)
        : null;
    if (desired == _room) return;
    final previous = _room;
    if (previous != null) _socket.leaveRoom(previous);
    if (desired != null) _socket.enterRoom(desired);
    _room = desired;
  }

  // Event scope
  /// Called by EventScope when the selected event changes: drops the old
  /// event's board and moves the live room. Fetching is the caller's call.
  void scopeToEvent(String eventId) {
    if (eventId == _eventId) return;
    _eventId = eventId;
    _clear();
    _syncRoom();
  }

  // Public API
  /// GET /scores/leaderboard?eventId=; the saved board shows first.
  /// [force]: always the server (10 s floor). [live]: no floor.
  Future<void> load({bool force = false, bool live = false}) async {
    final eventId = _eventId ?? EventScope.eventId;
    if (eventId == null) return;
    if (_eventId == null) {
      _eventId = eventId;
      _syncRoom();
    }
    if (_isLoading && _loadingEventId == eventId) return;
    final generation = ++_generation;
    _inFlightGeneration = generation;
    _loadingEventId = eventId;
    _isLoading = true;
    notifyListeners();
    if (_board == null && !force && !live) {
      // In memory: same frame as the event switch; else the disk.
      final saved =
          _repo.peekLeaderboardSync(eventId: eventId) ??
          await _repo.peekLeaderboard(eventId: eventId);
      if (generation != _generation) return;
      if (saved != null) {
        _board = saved.data;
        _hasData = true;
        _lastUpdatedAt = saved.savedAt.toLocal();
        notifyListeners();
      }
    }
    try {
      final board = await _repo.getLeaderboard(
        eventId: eventId,
        force: force,
        live: live,
      );
      if (generation != _generation) {
        if (generation == _meCarrierGeneration) {
          _meCarrierGeneration = null;
          _keepMeFrom(board, eventId);
        }
        return;
      }
      _board = board;
      _error = null;
      _lastUpdatedAt = DateTime.now();
    } catch (e, st) {
      if (generation != _generation) return;
      log.error('$_tag load failed', e, st);
      _error = 'load_failed';
    } finally {
      if (generation == _generation) {
        // Set on failure too, so loaders never spin forever.
        _hasData = true;
        _isLoading = false;
        _loadingEventId = null;
        notifyListeners();
      }
    }
  }

  /// Puts [rest]'s `me` on the socket-updated board (see
  /// [_meCarrierGeneration]).
  void _keepMeFrom(LeaderboardModel rest, String eventId) {
    final current = _board;
    if (current == null || eventId != _eventId) return;
    _board = LeaderboardModel(
      eventDayId: current.eventDayId,
      items: current.items,
      me: rest.me,
    );
    notifyListeners();
  }

  /// Always fetches: pull-to-refresh, and session changes, where a load
  /// still in flight belongs to the previous session (its `me` is wrong).
  Future<void> reload() {
    _isLoading = false;
    _loadingEventId = null;
    _meCarrierGeneration = null;
    return load(force: true);
  }

  /// Event entry or switch: the event's saved board shows at once (memory
  /// in the same frame), then the server's.
  Future<void> reloadForEvent() => load();

  /// Sign-out: drops the user's own rank (`me`); the public board stays
  /// until EventScope refetches it as a guest.
  void clearUser() {
    // A load in flight carries the previous user's `me`: never apply it.
    _meCarrierGeneration = null;
    final board = _board;
    if (board == null) return;
    _board = LeaderboardModel(
      eventDayId: board.eventDayId,
      items: board.items,
      me: const LeaderboardMeModel(points: 0, rank: null),
    );
    notifyListeners();
  }

  void _clear() {
    _generation++;
    _board = null;
    _isLoading = false;
    _loadingEventId = null;
    _hasData = false;
    _error = null;
    _lastUpdatedAt = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _leaderboardSub?.cancel();
    _connectedSub?.cancel();
    super.dispose();
  }
}
