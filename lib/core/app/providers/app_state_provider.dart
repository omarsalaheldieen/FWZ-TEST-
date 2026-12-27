import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fwz/core/app/event_scope.dart';
import 'package:fwz/core/app/providers/cart_provider.dart';
import 'package:fwz/core/app/providers/event_day_provider.dart';
import 'package:fwz/core/app/providers/leaderboard_provider.dart';
import 'package:fwz/core/app/providers/my_queues_provider.dart';
import 'package:fwz/core/app/providers/notification_provider.dart';
import 'package:fwz/core/app/providers/participation_provider.dart';
import 'package:fwz/core/app/providers/prizes_provider.dart';
import 'package:fwz/core/app/providers/quests_provider.dart';
import 'package:fwz/core/app/providers/raffles_provider.dart';
import 'package:fwz/core/app/providers/score_provider.dart';
import 'package:fwz/core/app/providers/settings_provider.dart';
import 'package:fwz/core/app/providers/staff_event_provider.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/app/session_restore_backoff.dart';
import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/cache/cache_policy.dart';
import 'package:fwz/core/network/overload/server_overload.dart';
import 'package:fwz/core/network/services/auth_service.dart';
import 'package:fwz/core/network/session_restore_gate.dart';
import 'package:fwz/core/realtime/socket_service.dart';
import 'package:fwz/core/routing/post_auth_navigator.dart';
import 'package:fwz/core/security/secure_storage_service.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/analytics/meta_events_service.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:fwz/core/services/push/push_notification_service.dart';
import 'package:fwz/core/storage/app_storage.dart';
import 'package:fwz/core/storage/user_storage.dart';
import 'package:fwz/data/models/user/user_model.dart';
import 'package:material_ui/material_ui.dart';

/// `restoring`: a session is stored but not confirmed yet; the app is open
/// and behaves as a guest until the check ends.
enum AppStatus {
  loading,
  restoring,
  onboarding,
  unauthenticated,
  authenticated,
}

class AppStateProvider extends ChangeNotifier with WidgetsBindingObserver {
  AppStateProvider() {
    WidgetsBinding.instance.addObserver(this);
  }

  final AuthService _authService = AuthService();
  // UserProvider is held here so Bootstrap can pass it to MultiProvider
  final UserProvider userProvider = UserProvider();

  AppStatus _status = AppStatus.loading;
  AppStatus get status => _status;

  bool get isAuthenticated => _status == AppStatus.authenticated;

  /// A stored session is not confirmed yet (top bars show a skeleton).
  bool get isRestoringSession => _status == AppStatus.restoring;

  /// A session check request is in flight (not parked offline or deferred).
  bool get isCheckingSession => _restoreInFlight;
  bool _restoreInFlight = false;

  Timer? _restoreRetryTimer;
  int _restoreRetryAttempt = 0;

  /// Resume refresh waiting for the socket to reconnect.
  StreamSubscription<void>? _resumeConnectedSub;
  Timer? _resumeFallbackTimer;

  /// The resume refresh runs anyway if the socket is not back by then.
  static const _resumeRefreshFallback = Duration(seconds: 5);

  // Session loads wait for the splash to lift (and never run in maintenance).
  bool _bootReady = false;
  bool _sessionLoadsStarted = false;

  void _setRestoring() => _status = AppStatus.restoring;

  /// Where a guest wanted to go when the login prompt opened; the router
  /// lands there after the next sign-in.
  String? _postAuthLocation;
  String? get postAuthLocation => _postAuthLocation;
  void setPostAuthLocation(String? location) => _postAuthLocation = location;

  /// True when the app launched offline with a stored token.
  /// ConnectivityViewModel then calls retryAuth() on reconnect.
  bool _pendingRetry = false;
  bool get pendingRetry => _pendingRetry;

  /// Re-runs token validation once an overload block ends.
  Timer? _overloadRetryTimer;

  /// Boot validation hit SYSTEM_OVERLOADED: the token is not judged; keep
  /// restoring and validate again after `retryAfter` (+ jitter).
  void _deferAuthForOverload() {
    _pendingRetry = true;
    _setRestoring();
    _overloadRetryTimer?.cancel();
    _overloadRetryTimer = Timer(
      ServerOverload.instance.remaining + ServerOverload.jitter(),
      () => unawaited(retryAuth()),
    );
  }

  /// Called once at startup by AppBootstrap. [skipNetworkCall] skips token
  /// validation when offline (avoids a long Dio timeout on a blank screen).
  Future<void> initialize({bool skipNetworkCall = false}) async {
    _status = AppStatus.loading;
    var restoreInBackground = false;

    try {
      final isFirstLaunch = AppStorage.isFirstLaunch;

      if (isFirstLaunch) {
        // iOS keeps the keychain after an uninstall: drop the old session.
        await SecureStorageService.clearAll();
        _status = AppStatus.onboarding;
        return;
      }

      final token = await SecureStorageService.getAccessToken();

      if (token == null || token.isEmpty) {
        // A guest: account-scoped cache entries use the guest key.
        ApiCache.instance.setAccount(null);
        _status = AppStatus.unauthenticated;
        return;
      }

      _setRestoring();

      // Offline with a token: wait for reconnect (retryAuth).
      if (skipNetworkCall) {
        _pendingRetry = true;
        return;
      }

      // Staff land on staff screens: check behind the splash.
      if (UserStorage.getUser()?.isStaff ?? false) {
        await _restoreSession();
        return;
      }

      restoreInBackground = true;
    } catch (_) {
      _status = AppStatus.unauthenticated;
    } finally {
      notifyListeners();
    }

    if (restoreInBackground) unawaited(_restoreSession());
  }

  /// Validates the stored session; never throws. Requests wait on
  /// [SessionRestoreGate] meanwhile. Offline / 5xx keep the session and retry.
  Future<void> _restoreSession() async {
    if (_restoreInFlight) return;
    _restoreInFlight = true;
    _restoreRetryTimer?.cancel();
    _setRestoring();
    SessionRestoreGate.begin();

    try {
      await _validateAndSetStatus();
      _pendingRetry = false;
      _restoreRetryAttempt = 0;
    } catch (e) {
      if (ServerOverload.isOverloadError(e)) {
        _deferAuthForOverload();
      } else if (_isTransientAuthError(e)) {
        _scheduleRestoreRetry();
      } else {
        _pendingRetry = false;
        _status = AppStatus.unauthenticated;
      }
    } finally {
      _restoreInFlight = false;
      SessionRestoreGate.end();
      notifyListeners();
    }

    if (_status == AppStatus.authenticated) _maybeStartSessionLoads();
  }

  /// Offline, timeout or a 5xx: says nothing about the session.
  static bool _isTransientAuthError(Object e) =>
      e is DioException &&
      (AuthService.isNetworkError(e) || (e.response?.statusCode ?? 0) >= 500);

  void _scheduleRestoreRetry() {
    _pendingRetry = true;
    _setRestoring();
    _restoreRetryTimer?.cancel();
    _restoreRetryTimer = Timer(
      restoreRetryDelay(_restoreRetryAttempt++),
      () => unawaited(retryAuth()),
    );
  }

  /// Reconnect, resume or a scheduled retry. No-op unless a stored session
  /// is still unconfirmed and no check is in flight.
  Future<void> retryAuth() async {
    if (!_pendingRetry || _restoreInFlight) return;

    await _restoreSession();

    // Settings failed too when the launch was offline.
    if (_status == AppStatus.authenticated) {
      SettingsProvider.instance.fetchSettings();
    }
  }

  /// Called by AppBootstrap once the splash is gone (skipped in maintenance).
  void onBootReady() {
    _bootReady = true;
    _maybeStartSessionLoads();
  }

  /// A sign-in or sign-out replaces any unconfirmed stored session.
  void _cancelPendingRestore() {
    _pendingRetry = false;
    _restoreRetryTimer?.cancel();
    _overloadRetryTimer?.cancel();
  }

  void _maybeStartSessionLoads() {
    if (!_bootReady || _sessionLoadsStarted || !isAuthenticated) return;
    startSessionLoads();
  }

  /// True for a signed-in staff account. Staff screens fetch their own data
  /// on entry, so the attendee data set and the socket are skipped for them.
  bool get isStaffSession =>
      _status == AppStatus.authenticated &&
      (userProvider.user?.isStaff ?? false);

  /// Post-auth loads shared by AppBootstrap, signIn() and retryAuth().
  /// Staff get the push token only; attendees get every enabled module.
  void startSessionLoads() {
    _sessionLoadsStarted = true;
    // Push token for every signed-in account.
    PushNotificationService.init();

    if (isStaffSession) {
      log.info(
        '[AppStateProvider] staff session — attendee loads + socket skipped',
      );
      return;
    }

    NotificationProvider.instance.refreshUnread();
    // Socket + active queue restore (REST is the source of truth).
    unawaited(SocketService.instance.connect());
    unawaited(ParticipationProvider.instance.restoreActive());
    // My tickets are per event: loaded on event entry (EventScope), not at
    // app start. Signing in inside an event loads them for that event.
    if (EventScope.eventId != null) {
      unawaited(UserTicketsProvider.instance.load());
    }
    unawaited(EventDayProvider.instance.load());
    // Per-user lists of the open event (quests, raffles, prizes,
    // leaderboard `me`, score); no-op before an event is opened.
    EventScope.onSessionChanged();
  }

  /// Core auth validation logic — shared by initialize() and retryAuth().
  Future<void> _validateAndSetStatus() async {
    final valid = await _authService.validateToken();

    if (valid) {
      await userProvider.loadFromStorage();
      _status = AppStatus.authenticated;
      // Covers restarts into an existing session (no login event).
      await _identifyUser();
      return;
    }

    // Access token rejected — try refreshing once.
    final refreshed = await _authService.refreshToken();

    if (refreshed) {
      final validAfter = await _authService.validateToken();
      if (validAfter) {
        await userProvider.loadFromStorage();
        _status = AppStatus.authenticated;
        await _identifyUser();
      } else {
        await _dropAccountCache();
        _status = AppStatus.unauthenticated;
      }
    } else {
      // Session is dead: guest requests must not carry its tokens.
      await SecureStorageService.clearTokens();
      await _dropAccountCache();
      _status = AppStatus.unauthenticated;
    }
  }

  /// Tells analytics and Meta who the stored user is; no-op without one.
  Future<void> _identifyUser() async {
    final user = userProvider.user;
    if (user == null) return;
    final userId = user.id.toString();
    await AnalyticsService.setUser(
      userId: userId,
      username: user.username,
      country: user.country,
    );
    await MetaEventsService.setUserId(userId);
  }

  /// The stored user is no longer signed in: guest keys from now on, and
  /// that account's saved responses are deleted.
  Future<void> _dropAccountCache() async {
    ApiCache.instance.setAccount(null);
    await ApiCache.instance.clearScope(CacheScope.account);
  }

  void forceUnauthenticated() {
    _status = AppStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    await AppStorage.completeOnboarding();
    _status = AppStatus.unauthenticated;
    notifyListeners();
  }

  /// Called after successful login (LoginViewModel) or account creation
  /// (CreatePasswordViewModel). Logs analytics login event.
  Future<void> signIn({bool isNewUser = false}) async {
    await userProvider.loadFromStorage();
    _cancelPendingRestore();
    _status = AppStatus.authenticated;

    await _identifyUser();
    if (isNewUser) {
      await AnalyticsService.logSignUp();
      // Signup only: campaigns treat it as a one-per-user conversion.
      await MetaEventsService.logCompletedRegistration();
    } else {
      await AnalyticsService.logLogin();
      await MetaEventsService.logLogin();
    }

    // No settings fetch: settings are public (global at launch, per event
    // on entry), the same for every account.

    // Push token always; attendee data + socket only for non-staff.
    startSessionLoads();

    notifyListeners();

    // Leave login/sign-up for the page the guest came from.
    PostAuthNavigator.afterSignIn(this);
  }

  /// Called on sign-out. Logs analytics logout event and clears user identity.
  Future<void> signOut() async {
    await AnalyticsService.logLogout();
    await AnalyticsService.clearUser();
    // Meta persists the user id across launches; clear it to avoid leaks.
    await MetaEventsService.clearUser();
    await userProvider.clearUser();
    // The account's saved responses (tickets, orders, prizes...) go too.
    await ApiCache.instance.clearScope(CacheScope.account);
    // Clear all singleton provider state so the next user starts fresh.
    NotificationProvider.instance.reset();
    CartProvider.instance.clear();
    // Public data stays: EventScope refetches it for the guest.
    UserTicketsProvider.instance.reset();
    EventDayProvider.instance.reset();
    // Lets the next sign-in re-register the device token.
    PushNotificationService.resetSession();
    ParticipationProvider.instance.reset();
    MyQueuesProvider.instance.reset();
    ScoreProvider.instance.reset();
    // The board is public: keep it, drop only the user's own rank.
    LeaderboardProvider.instance.clearUser();
    PrizesProvider.instance.reset();
    RafflesProvider.instance.reset();
    QuestsProvider.instance.reset();
    // The next staff account picks its own event.
    await StaffEventProvider.instance.clear();
    SocketService.instance.shutdown();
    _sessionLoadsStarted = false;
    _cancelPendingRestore();
    _postAuthLocation = null;
    _status = AppStatus.unauthenticated;
    notifyListeners();
    // Settings and the event catalogs are public: refill them as a guest.
    EventScope.onSessionChanged();
  }

  // App lifecycle
  /// Set when the app went to the background (paused), cleared on resume.
  bool _wasPaused = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      // Paused: tear the socket down so nothing retries in the background.
      if (state == AppLifecycleState.paused) {
        _wasPaused = true;
        unawaited(AnalyticsService.logAppBackgrounded());
        _cancelResumeRefresh();
        SocketService.instance.pauseForBackground();
      }
      return;
    }
    // Logged before the auth check: signed-out resumes count too.
    unawaited(AnalyticsService.logAppResumed());
    // Catalogs + settings for everyone (guests too), through the cache.
    // Only after a real background (paused), not a brief inactive (iOS
    // notification shade, permission dialog).
    if (_wasPaused) {
      _wasPaused = false;
      EventScope.onResume();
    }
    // Unconfirmed session: check now instead of waiting for the backoff.
    if (_status == AppStatus.restoring && _pendingRetry && !_restoreInFlight) {
      _restoreRetryTimer?.cancel();
      unawaited(retryAuth());
      return;
    }
    if (_status != AppStatus.authenticated) return;
    // Staff never open the socket or hold attendee state.
    if (isStaffSession) return;
    log.info('[AppStateProvider] app resumed — reconnecting + reconciling');
    final socket = SocketService.instance;
    final socketWasUp = socket.isConnected;
    socket.connect();
    // REST refetch is unconditional: a "connected" socket may be half-open.
    _refreshAfterResume(immediate: socketWasUp);
    // Checked in at the gate with the app in the background: eligibility
    // (activations/raffles/quests locks) reads today's ticket.
    if (EventScope.eventId != null) {
      unawaited(UserTicketsProvider.instance.reloadToday());
      // Day rollover while backgrounded.
      unawaited(EventDayProvider.instance.reload());
    }
  }

  /// Queue + score refresh for a resume: at once when the socket stayed up,
  /// else on its next connect (rooms re-joined) or after a fallback delay.
  void _refreshAfterResume({required bool immediate}) {
    _cancelResumeRefresh();
    void run() {
      _cancelResumeRefresh();
      // Shares the providers' own reconnect refetch: one request each.
      unawaited(ParticipationProvider.instance.reconcile());
      unawaited(ScoreProvider.instance.load());
    }

    if (immediate) {
      run();
      return;
    }
    _resumeConnectedSub = SocketService.instance.connected.listen((_) => run());
    _resumeFallbackTimer = Timer(_resumeRefreshFallback, run);
  }

  void _cancelResumeRefresh() {
    _resumeConnectedSub?.cancel();
    _resumeConnectedSub = null;
    _resumeFallbackTimer?.cancel();
    _resumeFallbackTimer = null;
  }

  @override
  void dispose() {
    _overloadRetryTimer?.cancel();
    _restoreRetryTimer?.cancel();
    _cancelResumeRefresh();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
