import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/realtime/socket_service.dart';
import 'package:fwz/features/no_internet/view/no_internet_page.dart';
import 'package:material_ui/material_ui.dart';

/// Offline overlay controller (not a ChangeNotifier, so GoRouter never
/// rebuilds): pushes NoInternetPage and nudges the socket when back.
class ConnectivityViewModel {
  final Connectivity _connectivity = Connectivity();

  /// Set by createRouter() — same key used by GoRouter.
  GlobalKey<NavigatorState>? navigatorKey;

  /// Set by AppBootstrap after creating AppStateProvider.
  AppStateProvider? appState;

  bool _isOnline = true;
  bool get isOnline => _isOnline;

  bool _noInternetShown = false;
  int _overlayRetryCount = 0;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  // Startup: OS-level check, then listen; returns isOnline for bootstrap.
  Future<bool> checkAndInit() async {
    final results = await _connectivity.checkConnectivity();
    _isOnline = _resultsOnline(results);

    // Start listening with debounce (connectivity_plus fires a false-negative
    // ~100-300ms after subscription on real devices).
    _subscription = _connectivity.onConnectivityChanged
        .transform(
          StreamTransformer<
            List<ConnectivityResult>,
            List<ConnectivityResult>
          >.fromHandlers(
            handleData: (data, sink) {
              Future.delayed(const Duration(milliseconds: 800), () {
                sink.add(data);
              });
            },
          ),
        )
        .listen(_onConnectivityChanged);

    return _isOnline;
  }

  // Called once the splash is gone and navigatorKey is live
  void showOfflineOverlayIfNeeded() {
    if (!_isOnline && !_noInternetShown) {
      // If navigatorKey isn't ready yet, retry after a frame (max 30 times).
      if (navigatorKey?.currentState == null) {
        if (_overlayRetryCount < 30) {
          _overlayRetryCount++;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            showOfflineOverlayIfNeeded();
          });
        }
        return;
      }
      _overlayRetryCount = 0;
      _pushOverlay();
    }
  }

  // Stream handler
  void _onConnectivityChanged(List<ConnectivityResult> results) {
    final nowOnline = _resultsOnline(results);

    if (nowOnline == _isOnline) return; // no real change
    _isOnline = nowOnline;

    if (!_isOnline) {
      _pushOverlay();
    } else {
      // Network is back: reconnect the socket, but only in the foreground
      // (backgrounded reconnects are left to AppStateProvider's resume).
      // Staff sessions never use the socket.
      final isStaff = appState?.isStaffSession ?? false;
      final signedIn = appState?.isAuthenticated ?? false;
      if (signedIn &&
          !isStaff &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        SocketService.instance.connect();
      }
      // Offline launch with a token: retryAuth first so the user lands on Home,
      // never on login.
      if (appState != null && appState!.pendingRetry) {
        _retryAuthThenPop();
      } else {
        _popOverlay();
      }
    }
  }

  // Push overlay on navigatorKey (not GoRouter)
  void _pushOverlay() {
    final nav = navigatorKey?.currentState;
    if (nav == null || _noInternetShown) return;

    _noInternetShown = true;
    nav
        .push(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => NoInternetPage(
              onRetry: () {
                // Manual retry: re-check connectivity
                _connectivity.checkConnectivity().then((results) {
                  _onConnectivityChanged(results);
                });
              },
            ),
          ),
        )
        .then((_) {
          // Self-heal flag if overlay is dismissed externally
          _noInternetShown = false;
        });
  }

  // Pop overlay; the user lands where they were
  void _popOverlay() {
    final nav = navigatorKey?.currentState;
    if (nav == null || !_noInternetShown) return;

    _noInternetShown = false;
    nav.pop();
  }

  // Reconnect with pendingRetry: retryAuth first so GoRouter redirects to
  // Home before the overlay pops.
  Future<void> _retryAuthThenPop() async {
    final state = appState;
    if (state == null) {
      _popOverlay();
      return;
    }

    // Small delay to let the network stack stabilize
    await Future.delayed(const Duration(milliseconds: 350));

    // retryAuth() calls notifyListeners() which triggers GoRouter redirect
    await state.retryAuth();

    // Give GoRouter one frame to process the redirect
    await Future.delayed(const Duration(milliseconds: 100));

    _popOverlay();
  }

  // Online results include vpn and other (some OEMs, tethering, VPN apps).
  bool _resultsOnline(List<ConnectivityResult> results) {
    if (results.contains(ConnectivityResult.none)) return false;
    return results.any(
      (r) =>
          r == ConnectivityResult.mobile ||
          r == ConnectivityResult.wifi ||
          r == ConnectivityResult.ethernet ||
          r == ConnectivityResult.vpn ||
          r == ConnectivityResult.other,
    );
  }

  void dispose() {
    _subscription?.cancel();
  }
}
