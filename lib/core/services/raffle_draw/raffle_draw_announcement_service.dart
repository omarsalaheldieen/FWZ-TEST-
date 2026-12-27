import 'dart:async';

import 'package:fwz/core/app/providers/raffles_provider.dart';
import 'package:fwz/core/realtime/socket_service.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:fwz/data/models/raffle/raffle_drawn_event.dart';
import 'package:fwz/features/raffles/view/raffle_win_announcement_page.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the raffle win screen above every route when raffle.drawn arrives.
class RaffleDrawAnnouncementService {
  RaffleDrawAnnouncementService._() {
    _wireSocket();
  }
  static final RaffleDrawAnnouncementService instance =
      RaffleDrawAnnouncementService._();

  /// ANSI-green log tag.
  static const _tag = '\x1B[32m[RaffleDrawAnnouncementService]\x1B[0m';

  /// Root navigator key, set by createRouter().
  GlobalKey<NavigatorState>? navigatorKey;

  StreamSubscription<Map<String, dynamic>>? _sub;

  int _showRetryCount = 0;

  void _wireSocket() {
    _sub = SocketService.instance.raffleDrawn.listen(_onDrawn);
  }

  void _onDrawn(Map<String, dynamic> payload) {
    final event = RaffleDrawnEvent.fromSocket(payload);
    log.info(
      '$_tag raffle.drawn ← raffle=${event.raffleId} entry=${event.entryId} '
      'hasFlicker=${event.hasFlicker}',
    );
    _showRetryCount = 0;
    _show(event);

    // Best-effort refresh of the raffle list (never blocks the screen);
    // past the cache and the 10 s request floor, so the result shows.
    if (RafflesProvider.instance.hasData) {
      unawaited(RafflesProvider.instance.refreshAfterDraw());
    }
  }

  void _show(RaffleDrawnEvent event) {
    final nav = navigatorKey?.currentState;
    if (nav == null) {
      // Navigator not ready yet (startup race): retry briefly.
      if (_showRetryCount >= 30) {
        log.error('$_tag navigator never became ready — dropping announcement');
        return;
      }
      _showRetryCount++;
      Future.delayed(const Duration(milliseconds: 300), () => _show(event));
      return;
    }
    nav.push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => RaffleWinAnnouncementPage(event: event),
      ),
    );
  }

  void dispose() {
    _sub?.cancel();
  }
}
