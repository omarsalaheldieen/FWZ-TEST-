import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/server_busy_banner.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/app/providers/events_provider.dart';
import 'package:fwz/core/app/providers/locale_provider.dart';
import 'package:fwz/core/app/providers/theme_provider.dart';
import 'package:fwz/core/app/providers/version_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/responsive/responsive_utils.dart';
import 'package:fwz/core/routing/app_router.dart';
import 'package:fwz/core/theme/app_theme.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/app_theme_controller.dart';
import 'package:fwz/core/theme/system_ui_overlay.dart';
import 'package:fwz/features/no_internet/view_model/connectivity_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppStateProvider _appState;
  late final ConnectivityViewModel _connectivity;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _appState = context.read<AppStateProvider>();
    _connectivity = context.read<ConnectivityViewModel>();
    _router = createRouter(
      _appState,
      _connectivity,
      context.read<VersionProvider>(),
    );
    // MaterialApp theme follows the flow on screen (FWZ / the event's
    // theme). The events list resolves events opened by id.
    AppThemeController.instance.attach(
      _router,
      eventLookup: EventsProvider.instance.find,
      events: EventsProvider.instance,
    );
  }

  @override
  void dispose() {
    AppThemeController.instance.detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<LocaleProvider, ThemeProvider>(
      builder: (context, localeProvider, themeProvider, _) {
        return ScreenUtilInit(
          designSize: ResponsiveUtils.designSizeForDevice(),
          minTextAdapt: true,
          splitScreenMode: true,
          // Waits for a real window size before the first build: some
          // Android devices report 0×0 first, which scaled every `.sp`
          // (and the cached text theme) to 0. The native splash covers it.
          ensureScreenSize: true,
          builder: (context, child) {
            return ValueListenableBuilder<AppThemeChoice>(
              valueListenable: AppThemeController.instance,
              builder: (context, themeType, _) => MaterialApp.router(
                debugShowCheckedModeBanner: false,
                routerConfig: _router,
                theme: AppTheme.light(
                  themeType,
                  localeProvider.locale.languageCode,
                ),
                darkTheme: AppTheme.dark(
                  themeType,
                  localeProvider.locale.languageCode,
                ),
                // An event theme with one mode overrides the user's setting.
                themeMode: switch (themeType.fixedBrightness) {
                  Brightness.dark => ThemeMode.dark,
                  Brightness.light => ThemeMode.light,
                  null => themeProvider.themeMode,
                },
                locale: localeProvider.locale,
                supportedLocales: AppLocalizations.supportedLocales,
                // Material, Cupertino and Widgets delegates, from material_ui.
                localizationsDelegates: [
                  AppLocalizations.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                // Keeps the system bars in sync with the resolved theme; the
                // busy banner sits above every route (and the splash). The
                // bridge passes theme and localizations to packages still on
                // flutter/material.dart (country_picker's sheet).
                builder: (context, child) {
                  return MaterialUiCompatibilityBridge(
                    child: AnnotatedRegion<SystemUiOverlayStyle>(
                      value: AppSystemUiOverlay.forBrightness(
                        Theme.of(context).brightness,
                        navBarColor: context.eventColorOr(
                          (p) => p.navBar,
                          fwz: () => context.appColors.navBar,
                        ),
                      ),
                      child: Stack(
                        fit: StackFit.passthrough,
                        children: [child!, const ServerBusyBanner()],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
