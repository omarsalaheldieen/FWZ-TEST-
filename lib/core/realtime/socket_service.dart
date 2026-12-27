import 'dart:async';

import 'package:fwz/core/config/app_config.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/network/overload/server_overload.dart';
import 'package:fwz/core/network/services/auth_service.dart';
import 'package:fwz/core/realtime/realtime_constants.dart';
import 'package:fwz/core/security/secure_storage_service.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

/// The single Socket.io connection. The socket is a hint, REST is the
/// truth: events only tell consumers to refetch.
class SocketService {
  SocketService._();
  static final SocketService instance = SocketService._();

  /// ANSI-cyan log tag.
  static const _tag = '\x1B[36m[SocketService]\x1B[0m';

  io.Socket? _socket;
  bool _connecting = false;
  bool _refreshingAuth = false;

  /// A connect() was held by a server overload; it runs once the block
  /// ends (cleared by sign-out / backgrounding).
  bool _connectDeferred = false;
  bool _overloadListening = false;

  /// Ref-counted rooms: subscribe on 0 → 1, unsubscribe on 1 → 0.
  final Map<String, int> _roomRefs = {};

  bool get isConnected => _socket?.connected ?? false;

  // Event streams
  final _queueUpdatedCtrl = StreamController<Map<String, dynamic>>.broadcast();
  final _participationUpdatedCtrl =
      StreamController<Map<String, dynamic>>.broadcast();
  final _scoreUpdatedCtrl = StreamController<Map<String, dynamic>>.broadcast();
  final _leaderboardUpdatedCtrl =
      StreamController<Map<String, dynamic>>.broadcast();
  final _raffleDrawnCtrl = StreamController<Map<String, dynamic>>.broadcast();
  final _connectedCtrl = StreamController<void>.broadcast();

  /// `queue.updated` on any subscribed `activation:{id}` room.
  /// Payload: { activationId, status }.
  Stream<Map<String, dynamic>> get queueUpdated => _queueUpdatedCtrl.stream;

  /// `participation.updated` on the automatic `user:{userId}` room.
  /// Payload: { participationId, activationId, status, result }.
  Stream<Map<String, dynamic>> get participationUpdated =>
      _participationUpdatedCtrl.stream;

  /// `score.updated` on the automatic `user:{userId}` room: the full score
  /// state of one event ({ eventId, points, rank }).
  Stream<Map<String, dynamic>> get scoreUpdated => _scoreUpdatedCtrl.stream;

  /// `leaderboard.updated` on `leaderboard:event:{eventId}`.
  /// Payload: { eventDayId, items[] }.
  Stream<Map<String, dynamic>> get leaderboardUpdated =>
      _leaderboardUpdatedCtrl.stream;

  /// `raffle.drawn` on the automatic `user:{userId}` room (display-only).
  Stream<Map<String, dynamic>> get raffleDrawn => _raffleDrawnCtrl.stream;

  /// Fires after every (re)connect, once rooms are re-subscribed; consumers
  /// refetch their REST truth here.
  Stream<void> get connected => _connectedCtrl.stream;

  // Lifecycle
  /// Idempotent: builds and connects when there is no socket, forces a
  /// reconnect when it exists but is down, no-op when connected.
  Future<void> connect() async {
    if (_connecting) return;
    // Overloaded server: no handshake until retryAfter has passed.
    if (ServerOverload.instance.isBlocked) {
      _deferConnectUntilUnblocked();
      return;
    }
    final existing = _socket;
    if (existing != null) {
      if (!existing.connected) {
        log.info(
          '$_tag connect() nudge — forcing reconnect on existing socket',
        );
        existing.connect();
      }
      return;
    }
    _connecting = true;
    try {
      // Fresh token, so the handshake isn't refused for an expired one.
      final token = await AuthService.freshAccessToken();
      if (token == null || token.isEmpty) return;
      _buildAndConnect(token);
    } finally {
      _connecting = false;
    }
  }

  /// Full teardown on sign-out. Clears room refs — the next user must not
  /// inherit this user's subscriptions.
  void shutdown() {
    _connectDeferred = false;
    _roomRefs.clear();
    _disposeSocket();
  }

  void _deferConnectUntilUnblocked() {
    if (_connectDeferred) return;
    _connectDeferred = true;
    log.info('$_tag connect held — server overloaded');
    if (_overloadListening) return;
    _overloadListening = true;
    ServerOverload.instance.addListener(_onOverloadChanged);
  }

  void _onOverloadChanged() {
    if (ServerOverload.instance.value != null || !_connectDeferred) return;
    _connectDeferred = false;
    // Spread reconnects of many clients after the same retryAfter.
    Future.delayed(ServerOverload.jitter(), () {
      if (!ServerOverload.instance.isBlocked) unawaited(connect());
    });
  }

  /// Disposes the socket while backgrounded so nothing can retry. Room refs
  /// are kept and re-subscribed on the next connect().
  void pauseForBackground() {
    _connectDeferred = false;
    if (_socket == null) return;
    log.info('$_tag app backgrounded — disposing socket (no background retry)');
    _disposeSocket();
  }

  void _disposeSocket() {
    // dispose(), never close()/disconnect(): known iOS memory leak.
    _socket?.dispose();
    _socket = null;
  }

  void _buildAndConnect(String token) {
    // Explicit :443 works around socket_io_client's port-0 URL bug.
    final url = '${AppConfig.base}:443';
    log.info('$_tag connecting to $url');

    final socket = io.io(
      url,
      io.OptionBuilder()
          .setTransports(['websocket']) // websocket only, never polling
          .disableAutoConnect() // token must be attached before connect
          // Reconnects only through explicit connect() calls (foreground).
          .disableReconnection()
          // io.io() caches sockets per URL; force a new one for fresh auth.
          .enableForceNew()
          .setAuth({'token': token})
          .build(),
    );
    _socket = socket;

    socket.onConnect((_) {
      log.info('$_tag connected');
      _resubscribeAll();
      _connectedCtrl.add(null);
      unawaited(AnalyticsService.logSocketConnected());
    });

    socket.onConnectError((err) => _handleConnectError(err));

    socket.onDisconnect((reason) {
      // No auto-reconnect: stays down until connect() is called again.
      log.info('$_tag disconnected: $reason');
      unawaited(
        AnalyticsService.logSocketDisconnected(
          reason: reason?.toString() ?? 'unknown',
        ),
      );
    });

    socket.on(RealtimeEvents.queueUpdated, (data) {
      log.info('$_tag queue.updated ← $data');
      if (data is Map) {
        _queueUpdatedCtrl.add(Map<String, dynamic>.from(data));
      }
    });

    socket.on(RealtimeEvents.participationUpdated, (data) {
      log.info('$_tag participation.updated ← $data');
      if (data is Map) {
        _participationUpdatedCtrl.add(Map<String, dynamic>.from(data));
      }
    });

    socket.on(RealtimeEvents.scoreUpdated, (data) {
      log.info('$_tag score.updated ← $data');
      if (data is Map) {
        _scoreUpdatedCtrl.add(Map<String, dynamic>.from(data));
      }
    });

    socket.on(RealtimeEvents.leaderboardUpdated, (data) {
      log.info('$_tag leaderboard.updated ← $data');
      if (data is Map) {
        _leaderboardUpdatedCtrl.add(Map<String, dynamic>.from(data));
      }
    });

    socket.on(RealtimeEvents.raffleDrawn, (data) {
      log.info('$_tag raffle.drawn ← $data');
      if (data is Map) {
        _raffleDrawnCtrl.add(Map<String, dynamic>.from(data));
      }
    });

    socket.connect();
  }

  /// UNAUTHENTICATED at handshake: refresh once and rebuild the socket.
  Future<void> _handleConnectError(dynamic err) async {
    final message = err?.toString() ?? '';
    log.error('$_tag connect_error: $message');

    // Handshake refused because the server is overloaded: stop and wait.
    if (message.contains(AppErrorCode.systemOverloaded)) {
      ServerOverload.instance.trip(_retryAfterOf(err));
      _disposeSocket();
      _deferConnectUntilUnblocked();
      return;
    }

    if (!message.contains(RealtimeErrorCodes.unauthenticated)) return;
    if (_refreshingAuth) return;
    _refreshingAuth = true;

    try {
      bool refreshed;
      try {
        refreshed = await AuthService().refreshToken();
      } catch (e) {
        // Overloaded: keep the session; reconnect once the block ends.
        if (ServerOverload.isOverloadError(e)) {
          _disposeSocket();
          _deferConnectUntilUnblocked();
          return;
        }
        refreshed = false;
      }
      if (!refreshed) {
        // Session is dead: keep the socket down.
        _disposeSocket();
        return;
      }
      final token = await SecureStorageService.getAccessToken();
      if (token == null || token.isEmpty) return;
      // Rebuild for a fresh handshake; room refs survive the rebuild.
      _disposeSocket();
      _buildAndConnect(token);
    } finally {
      _refreshingAuth = false;
    }
  }

  /// `retryAfter` (seconds) from a connect_error's `data`, else the
  /// overload fallback.
  static Duration _retryAfterOf(dynamic err) {
    final data = err is Map ? (err['data'] ?? err) : null;
    final raw = data is Map ? data['retryAfter'] : null;
    final seconds = raw is num ? raw.ceil() : int.tryParse('${raw ?? ''}');
    if (seconds == null || seconds <= 0) {
      return ServerOverload.fallbackRetryAfter;
    }
    return Duration(
      seconds: seconds.clamp(1, ServerOverload.maxRetryAfter.inSeconds),
    );
  }

  // Rooms
  /// Ref-counted enter. Emits the `subscribe` frame only for the first
  /// consumer of a room. FORBIDDEN is never retried (backend doc).
  void enterRoom(String room) {
    final count = _roomRefs[room] ?? 0;
    _roomRefs[room] = count + 1;
    if (count == 0) _emitSubscribe(room);
  }

  /// True while at least one consumer holds [room].
  bool holdsRoom(String room) => _roomRefs.containsKey(room);

  /// Ref-counted leave. Never call it with `user:{userId}` (server-managed).
  void leaveRoom(String room) {
    final count = _roomRefs[room] ?? 0;
    if (count <= 1) {
      _roomRefs.remove(room);
      _emitUnsubscribe(room);
    } else {
      _roomRefs[room] = count - 1;
    }
  }

  void _resubscribeAll() {
    for (final room in _roomRefs.keys) {
      _emitSubscribe(room);
    }
  }

  void _emitSubscribe(String room) {
    final socket = _socket;
    if (socket == null || !socket.connected) {
      // Not an error: onConnect re-subscribes every held room.
      log.info('$_tag subscribe $room deferred — socket not connected');
      return;
    }
    // No retry on failure; REST keeps the screen correct anyway.
    socket.emitWithAck(
      'subscribe',
      {'room': room},
      ack: (dynamic ack) {
        final ok = ack is Map && ack['ok'] == true;
        if (ok) {
          log.info('$_tag subscribed → $room');
        } else {
          final code = ack is Map ? ack['code'] : ack;
          log.error('$_tag subscribe $room failed: $code');
        }
      },
    );
  }

  void _emitUnsubscribe(String room) {
    final socket = _socket;
    if (socket == null || !socket.connected) return;
    socket.emitWithAck('unsubscribe', {'room': room}, ack: (dynamic _) {});
  }
}
