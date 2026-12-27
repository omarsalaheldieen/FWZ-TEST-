import 'dart:async';

import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:fwz/core/app/app.dart';
import 'package:fwz/core/app/providers/activations_provider.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/app/providers/banner_provider.dart';
import 'package:fwz/core/app/providers/cart_provider.dart';
import 'package:fwz/core/app/providers/event_day_provider.dart';
import 'package:fwz/core/app/providers/event_provider.dart';
import 'package:fwz/core/app/providers/events_provider.dart';
import 'package:fwz/core/app/providers/featured_games_provider.dart';
import 'package:fwz/core/app/providers/leaderboard_provider.dart';
import 'package:fwz/core/app/providers/locale_provider.dart';
import 'package:fwz/core/app/providers/my_queues_provider.dart';
import 'package:fwz/core/app/providers/navigation_mode_provider.dart';
import 'package:fwz/core/app/providers/notification_provider.dart';
import 'package:fwz/core/app/providers/participation_provider.dart';
import 'package:fwz/core/app/providers/prizes_provider.dart';
import 'package:fwz/core/app/providers/quests_provider.dart';
import 'package:fwz/core/app/providers/raffles_provider.dart';
import 'package:fwz/core/app/providers/score_provider.dart';
import 'package:fwz/core/app/providers/settings_provider.dart';
import 'package:fwz/core/app/providers/staff_event_provider.dart';
import 'package:fwz/core/app/providers/theme_provider.dart';
import 'package:fwz/core/app/providers/tickets_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/app/providers/version_provider.dart';
import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/analytics/meta_events_service.dart';
import 'package:fwz/core/services/code_push/code_push_service.dart';
import 'package:fwz/core/services/push/push_notification_service.dart';
import 'package:fwz/features/no_internet/view_model/connectivity_view_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key});

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  late final AppStateProvider _appState;
  late final ConnectivityViewModel _connectivity;
  bool _splashRemoved = false;

  static const _settingsWait = Duration(seconds: 3);

  @override
  void initState() {
    super.initState();
    _appState = AppStateProvider();
    _connectivity = ConnectivityViewModel();
    _connectivity.appState = _appState;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _init();
    });
  }

  Future<void> _init() async {
    // Cache housekeeping (expired entries, size cap) off the launch path.
    unawaited(ApiCache.instance.sweep());

    // Settings: the last saved values first; the network is waited for only
    // without them or when they say maintenance (capped, fails open).
    final settings = SettingsProvider.instance;
    final hasCachedSettings = settings.loadCached();
    final settingsFetch = settings.fetchSettings();
    if (!hasCachedSettings || settings.isMaintenanceMode) {
      await settingsFetch.timeout(_settingsWait, onTimeout: () {});
    }

    // Fire-and-forget; the router redirects to /force-update when needed.
    unawaited(VersionProvider.instance.checkForUpdate());

    // Analytics SDK setup runs beside the session steps; still done before
    // the splash lifts, so no event fires ahead of it.
    final analyticsReady = _initAnalytics();
    try {
      final isOnline = await _connectivity.checkAndInit();
      await _appState.initialize(skipNetworkCall: !isOnline);
    } catch (_) {
      _appState.forceUnauthenticated();
    }
    await analyticsReady;

    await _waitForNavigatorReady();
    await Future.delayed(Duration.zero);
    await _waitForFrame();

    if (!_splashRemoved) {
      _splashRemoved = true;
      FlutterNativeSplash.remove();
    }

    // Before the maintenance gate: a patch may be the fix.
    unawaited(CodePushService.instance.start());

    // Maintenance: show the server-down overlay and skip the startup loads.
    if (settings.isMaintenanceMode) {
      _showMaintenance();
      return;
    }
    // The fresh settings can still turn maintenance on.
    unawaited(
      settingsFetch.then((_) {
        if (settings.isMaintenanceMode) _showMaintenance();
      }),
    );

    _connectivity.showOfflineOverlayIfNeeded();

    // Public events list for the landing page; no token needed.
    if (!_appState.isStaffSession) unawaited(EventsProvider.instance.load());

    // Push permission + channel on every launch, signed in or not.
    PushNotificationService.initEarly();

    // iOS ATT after the push prompt (iOS shows one system dialog at a time).
    unawaited(
      Future.delayed(
        const Duration(seconds: 2),
        MetaEventsService.requestTrackingConsent,
      ),
    );

    // Signed-in startup now, or when the background session check ends
    // (staff: push token only; see startSessionLoads).
    _appState.onBootReady();
  }

  Future<void> _initAnalytics() async {
    try {
      await AnalyticsService.init();
      // Must init before any conversion event fires.
      await MetaEventsService.init();
    } catch (_) {
      // Non-fatal; the app runs without analytics.
    }
  }

  void _showMaintenance() {
    DioClient.serverDown.showForMaintenance(() async {
      // Always the server: a saved copy would keep saying maintenance.
      await SettingsProvider.instance.fetchSettings(force: true);
      return !SettingsProvider.instance.isMaintenanceMode;
    });
  }

  Future<void> _waitForNavigatorReady() async {
    int attempts = 0;
    while (_connectivity.navigatorKey?.currentState == null && attempts < 30) {
      await _waitForFrame();
      attempts++;
    }
  }

  Future<void> _waitForFrame() {
    final completer = Completer<void>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      completer.complete();
    });
    return completer.future;
  }

  @override
  void dispose() {
    _connectivity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _appState),
        ChangeNotifierProvider.value(value: _appState.userProvider),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        Provider.value(value: _connectivity),
        ChangeNotifierProvider.value(value: EventsProvider.instance),
        ChangeNotifierProvider.value(value: EventProvider.instance),
        ChangeNotifierProvider.value(value: BannerProvider.instance),
        ChangeNotifierProvider.value(value: FeaturedGamesProvider.instance),
        ChangeNotifierProvider.value(value: TicketsProvider.instance),
        ChangeNotifierProvider.value(value: CartProvider.instance),
        ChangeNotifierProvider.value(value: PrizesProvider.instance),
        ChangeNotifierProvider.value(value: ActivationsProvider.instance),
        ChangeNotifierProvider.value(value: RafflesProvider.instance),
        ChangeNotifierProvider.value(value: QuestsProvider.instance),
        ChangeNotifierProvider.value(value: UserTicketsProvider.instance),
        ChangeNotifierProvider.value(value: EventDayProvider.instance),
        ChangeNotifierProvider.value(value: MyQueuesProvider.instance),
        ChangeNotifierProvider.value(value: ParticipationProvider.instance),
        ChangeNotifierProvider.value(value: ScoreProvider.instance),
        ChangeNotifierProvider.value(value: LeaderboardProvider.instance),
        ChangeNotifierProvider.value(value: NotificationProvider.instance),
        ChangeNotifierProvider.value(value: VersionProvider.instance),
        ChangeNotifierProvider.value(value: NavigationModeProvider.instance),
        ChangeNotifierProvider.value(value: SettingsProvider.instance),
        ChangeNotifierProvider.value(value: StaffEventProvider.instance),
      ],
      child: const MyApp(),
    );
  }
}
