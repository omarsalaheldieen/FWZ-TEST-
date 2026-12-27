import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:fwz/core/app/app_bootstrap.dart';
import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/config/app_config.dart';
import 'package:fwz/core/storage/app_storage.dart';
import 'package:fwz/core/storage/user_storage.dart';
import 'package:fwz/core/theme/fwz_theme.dart';
import 'package:fwz/core/theme/system_ui_overlay.dart';
import 'package:fwz/firebase_options.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Must run before runApp (foreground-service isolate port).
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS)) {
    FlutterForegroundTask.initCommunicationPort();
  }

  // Portrait only on phones
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS)) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  // Desktop window constraints
  final isDesktop =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.macOS ||
          defaultTargetPlatform == TargetPlatform.linux);

  if (isDesktop) {
    await windowManager.ensureInitialized();
    const minSize = Size(400, 600);
    const windowOptions = WindowOptions(
      size: Size(1200, 800),
      minimumSize: minSize,
      center: true,
      title: 'FWZ',
    );
    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  const envFromDefine = String.fromEnvironment('ENV');
  final environment = envFromDefine.isNotEmpty
      ? (envFromDefine == 'prod' ? AppEnvironment.prod : AppEnvironment.dev)
      : (kReleaseMode ? AppEnvironment.prod : AppEnvironment.dev);

  AppConfig.init(environment);

  await AppStorage.init();

  // API response cache: before the first frame so providers can render
  // saved data at once. The stored user is the account until the session
  // check says otherwise (an offline cold start still finds its entries).
  await ApiCache.instance.init();
  ApiCache.instance.setAccount(UserStorage.getUser()?.id);

  // First-frame system bars from the saved theme (avoids a black flash).
  final savedThemeMode = AppStorage.getThemeMode();
  final resolvedBrightness = savedThemeMode == ThemeMode.system
      ? WidgetsBinding.instance.platformDispatcher.platformBrightness
      : (savedThemeMode == ThemeMode.dark ? Brightness.dark : Brightness.light);
  SystemChrome.setSystemUIOverlayStyle(
    // The app opens on the FWZ theme (events home / auth).
    AppSystemUiOverlay.forBrightness(
      resolvedBrightness,
      navBarColor: FwzTheme.colors(resolvedBrightness).navBar,
    ),
  );

  runApp(const AppBootstrap());
}
