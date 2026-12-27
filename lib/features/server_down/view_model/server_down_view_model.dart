import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fwz/core/network/overload/server_overload.dart';
import 'package:fwz/features/server_down/view/server_down_page.dart';
import 'package:material_ui/material_ui.dart';

/// Server-down overlay controller (not a ChangeNotifier, so no router
/// refresh): shows ServerDownPage; Retry replays the failed request.
class ServerDownViewModel {
  /// Set by createRouter() — same key used by GoRouter.
  GlobalKey<NavigatorState>? navigatorKey;

  /// The main Dio (with all interceptors), used to replay requests.
  Dio? dio;

  bool _serverDownShown = false;

  /// From ErrorInterceptor on 500/502/503: [requestOptions] is replayed on
  /// retry and [statusCode] is shown.
  void showServerDownOverlay({
    required RequestOptions requestOptions,
    required int statusCode,
  }) {
    final nav = navigatorKey?.currentState;
    if (nav == null || _serverDownShown) return;

    _serverDownShown = true;
    nav
        .push(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => ServerDownPage(
              statusCode: statusCode,
              onRetry: () => _handleRetry(requestOptions),
            ),
          ),
        )
        .then((_) {
          // Self-heal flag if overlay is dismissed externally.
          _serverDownShown = false;
        });
  }

  /// Maintenance mode: the same overlay, nothing to replay. [onRetryCheck]
  /// returns true once maintenance is over and the overlay pops.
  void showForMaintenance(Future<bool> Function() onRetryCheck) {
    final nav = navigatorKey?.currentState;
    if (nav == null || _serverDownShown) return;

    _serverDownShown = true;
    nav
        .push(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => ServerDownPage(
              statusCode: 503,
              onRetry: () async {
                final maintenanceOver = await onRetryCheck();
                if (maintenanceOver) _popOverlay();
                return maintenanceOver;
              },
            ),
          ),
        )
        .then((_) {
          _serverDownShown = false;
        });
  }

  // Pop the overlay; the user lands where they were
  void _popOverlay() {
    final nav = navigatorKey?.currentState;
    if (nav == null || !_serverDownShown) return;

    _serverDownShown = false;
    nav.pop();
  }

  /// Replays the original request; true when it succeeds.
  Future<bool> _handleRetry(RequestOptions requestOptions) async {
    final client = dio;
    if (client == null) return false;

    try {
      // Clear the retry count so RetryInterceptor can retry again if needed.
      requestOptions.extra.remove('retry_count');

      await client.fetch(requestOptions);

      // Succeeded: pop the overlay
      _popOverlay();
      return true;
    } on DioException catch (e) {
      // Still 5xx, or told to wait: stay (the busy banner shows the wait)
      if (ServerOverload.isOverloadError(e)) return false;
      final code = e.response?.statusCode;
      final stillServerError = code == 500 || code == 502 || code == 503;

      if (!stillServerError) {
        // Another error (e.g. 401): pop and let the normal flow handle it
        _popOverlay();
      }
      return false;
    } catch (_) {
      // Unexpected error: pop the overlay
      _popOverlay();
      return false;
    }
  }
}
