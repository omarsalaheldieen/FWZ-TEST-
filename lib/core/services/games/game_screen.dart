import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:go_router/go_router.dart';

/// Native full-screen page that shows a game from `assets/games/`. It only
/// passes JSON messages; see `.claude/SHAKE_WELL_REFERENCE.md`.
class GameScreen {
  GameScreen._();

  static const _channel = MethodChannel('com.fwz/game');

  static bool _isOpen = false;

  /// Shows the game in [folder]. Any navigation closes it, so a tapped
  /// notification shows its page.
  static Future<void> open(
    GoRouter router,
    String folder, {
    required void Function(Map<String, dynamic> message) onMessage,
  }) async {
    if (!_isOpen) {
      _isOpen = true;
      final delegate = router.routerDelegate;
      final page = delegate.currentConfiguration;
      void onNavigation() {
        if (delegate.currentConfiguration != page) unawaited(close());
      }

      delegate.addListener(onNavigation);
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'closed') {
          _isOpen = false;
          delegate.removeListener(onNavigation);
          return;
        }
        // Without this an error would vanish in the native reply.
        try {
          onMessage(
            jsonDecode(call.arguments as String) as Map<String, dynamic>,
          );
        } catch (e, st) {
          AppLogger().error('[GameScreen] message failed', e, st);
        }
      });
    }
    await _channel.invokeMethod<void>('open', folder);
  }

  static Future<void> send(Map<String, dynamic> message) =>
      _channel.invokeMethod<void>('send', jsonEncode(message));

  static Future<void> close() => _channel.invokeMethod<void>('close');
}
