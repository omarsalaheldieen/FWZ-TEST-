import 'dart:io';

import 'package:app_badge_plus/app_badge_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:fwz/core/app/providers/notification_provider.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/security/secure_storage_service.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/data/models/notification/device_token_request.dart';
import 'package:fwz/data/repositories/notification_repository.dart';
import 'package:fwz/firebase_options.dart';
import 'package:go_router/go_router.dart';

// Background message handler (top-level; @pragma keeps it in AOT builds)
@pragma('vm:entry-point')
Future<void> _onBackgroundMessage(RemoteMessage message) async {
  if (kDebugMode) {
    AppLogger().debug('FCM background message: ${message.messageId}');
  }
  // Separate isolate: refresh the badge from the server count.
  await PushNotificationService._refreshBadgeInBackground();
}

// Notification tap while backgrounded or terminated (top-level)
@pragma('vm:entry-point')
void _onBackgroundNotificationResponse(NotificationResponse response) {
  PushNotificationService._navigateToNotifications();
}

/// FCM + local notifications. initEarly() at launch (permission, channel);
/// init() after sign-in (token, listeners). Both are idempotent.
class PushNotificationService {
  PushNotificationService._();

  static final _messaging = FirebaseMessaging.instance;
  static final _localNotifications = FlutterLocalNotificationsPlugin();

  static const _channelId = 'fwz_notifications_v2';
  static const _channelName = 'FWZ Notifications';

  /// Android raw sound resource, without extension
  /// (android/app/src/main/res/raw/notification_sound.*).
  static const _androidSoundResourceName = 'notification_sound';

  /// iOS bundled sound file (.aiff/.wav/.caf, up to 30 s), added to the
  /// Xcode "Copy Bundle Resources" phase.
  static const _iosSoundFileName = 'notification_sound.aiff';

  /// Short double buzz (channel on Android 8+, per notification before).
  static final _vibrationPattern = Int64List.fromList([0, 250, 120, 250]);

  static bool _earlyInitDone = false;
  static bool _initDone = false;

  /// FCM listeners and the cold-start tap, attached once per process so a
  /// re-login doesn't show each push twice.
  static bool _listenersWired = false;

  /// Called on sign-out so the next sign-in re-registers the device token
  /// (permission, channel and listeners are kept).
  static void resetSession() {
    _initDone = false;
  }

  /// Root navigator key, set by createRouter().
  static GlobalKey<NavigatorState>? navigatorKey;

  // Phase 1: at launch, before auth
  static Future<void> initEarly() async {
    if (_earlyInitDone) return;
    _earlyInitDone = true;

    // Lets NotificationProvider update the badge without importing this.
    PushNotificationBadgeSync.register(_setBadge);

    // Background handler must be registered before any other FCM setup.
    FirebaseMessaging.onBackgroundMessage(_onBackgroundMessage);

    // Request system permission dialog — fires immediately on launch.
    await _requestPermission();

    // Set up local notification channel and tap handler.
    await _setupLocalNotifications();

    AppLogger().info(
      'PushNotificationService: early init done (permission + channel)',
    );
  }

  static void _logMessage(String source, RemoteMessage message) {
    AppLogger().info('''
FCM [$source]
messageId: ${message.messageId}
from: ${message.from}
sentTime: ${message.sentTime}
category: ${message.category}
collapseKey: ${message.collapseKey}
contentAvailable: ${message.contentAvailable}
mutableContent: ${message.mutableContent}
ttl: ${message.ttl}

notification:
  title: ${message.notification?.title}
  body: ${message.notification?.body}

data:
  ${message.data}

raw:
  $message
''');
  }

  // Phase 2: after auth
  static Future<void> init() async {
    // Phase 1 must always run first.
    if (!_earlyInitDone) await initEarly();

    if (_initDone) return;
    _initDone = true;

    // Get FCM token and POST it to /me/device-tokens.
    await _registerToken();

    if (_listenersWired) return;
    _listenersWired = true;

    // Re-register whenever FCM rotates the token.
    _messaging.onTokenRefresh.listen((newToken) {
      AppLogger().info('FCM token refreshed — re-registering');
      _registerTokenString(newToken);
    });

    // Foreground message: show it, refresh the unread count and badge.
    FirebaseMessaging.onMessage.listen((message) {
      _logMessage('foreground', message);

      _showLocalNotification(message);
      NotificationProvider.instance.refreshUnread();
    });

    // Tap while backgrounded
    FirebaseMessaging.onMessageOpenedApp.listen((_) {
      AppLogger().debug('FCM notification tapped (background)');
      _navigateToNotifications();
    });

    // Tap that cold-started the app
    final initial = await _messaging.getInitialMessage();
    if (initial != null) {
      AppLogger().debug('FCM notification tapped (terminated/cold-start)');
      // Delay one frame so the router is fully mounted before we push.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigateToNotifications();
      });
    }

    AppLogger().info('PushNotificationService: init done (token + listeners)');
  }

  // Navigation (used by all three tap paths)
  static void _navigateToNotifications() {
    final nav = navigatorKey?.currentState;
    if (nav == null) {
      AppLogger().warning(
        'PushNotificationService: navigatorKey not set — cannot navigate',
      );
      return;
    }
    // push() keeps the back stack (go() would replace it).
    final context = nav.context;
    GoRouter.of(context).push(AppRoutes.notifications);
  }

  // Permission
  static Future<void> _requestPermission() async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );
      AppLogger().info(
        'Notification permission: ${settings.authorizationStatus}',
      );
    } catch (e) {
      AppLogger().warning(
        'PushNotificationService: permission request failed — $e',
      );
    }
  }

  // Local notification channel + tap handler
  static Future<void> _setupLocalNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/launcher_icon');
    const iosInit = DarwinInitializationSettings(
      // Permission already handled by FirebaseMessaging.requestPermission.
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _localNotifications.initialize(
      settings: const InitializationSettings(
        android: androidInit,
        iOS: iosInit,
      ),
      // Foreground tap: user taps the local notification while app is open.
      onDidReceiveNotificationResponse: (response) {
        AppLogger().debug('Local notification tapped (foreground)');
        _navigateToNotifications();
      },
      // Background tap: handled by the top-level function below.
      onDidReceiveBackgroundNotificationResponse:
          _onBackgroundNotificationResponse,
    );

    final channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      importance: Importance.high,
      playSound: true,
      sound: RawResourceAndroidNotificationSound(_androidSoundResourceName),
      enableVibration: true,
      vibrationPattern: _vibrationPattern,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  // Token registration
  static Future<void> _registerToken() async {
    try {
      if (Platform.isIOS) {
        final apnsToken = await _waitForApnsToken();
        if (apnsToken == null) {
          AppLogger().warning(
            'PushNotificationService: APNS token unavailable — cannot issue '
            'an FCM token yet. This will be picked up by the '
            'onTokenRefresh listener once APNs delivers it.',
          );
          return;
        }
      }

      final token = await _messaging.getToken();
      if (token != null) {
        await _registerTokenString(token);
      } else {
        AppLogger().warning('PushNotificationService: FCM returned null token');
      }
    } catch (e) {
      AppLogger().warning(
        'PushNotificationService: could not get FCM token — $e',
      );
    }
  }

  /// Polls for the iOS APNS token (it arrives asynchronously); null if it
  /// never shows up.
  static Future<String?> _waitForApnsToken() async {
    for (var attempt = 0; attempt < 5; attempt++) {
      final apns = await _messaging.getAPNSToken();
      if (apns != null) return apns;
      await Future.delayed(const Duration(seconds: 2));
    }
    return null;
  }

  static Future<void> _registerTokenString(String token) async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      final String deviceId;
      final String deviceName;
      final String platform;

      if (Platform.isAndroid) {
        final info = await deviceInfo.androidInfo;
        deviceId = info.id;
        deviceName = '${info.brand} ${info.model}';
        platform = 'ANDROID';
      } else {
        final info = await deviceInfo.iosInfo;
        deviceId = info.identifierForVendor ?? 'unknown-ios';
        deviceName = info.name;
        platform = 'IOS';
      }

      await NotificationRepository.instance.registerDeviceToken(
        DeviceTokenRequest(
          deviceId: deviceId,
          token: token,
          platform: platform,
          deviceName: deviceName,
        ),
      );

      AppLogger().info(
        'PushNotificationService: device token registered ($platform)',
      );
    } catch (e) {
      AppLogger().warning(
        'PushNotificationService: device token registration failed — $e',
      );
    }
  }

  // Foreground local notification
  static void _showLocalNotification(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    _localNotifications.show(
      id: notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/launcher_icon',
          playSound: true,
          sound: RawResourceAndroidNotificationSound(_androidSoundResourceName),
          enableVibration: true,
          vibrationPattern: _vibrationPattern,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          sound: _iosSoundFileName,
        ),
      ),
    );
  }

  // App icon badge (skipped on launchers without badge support)
  static Future<void> _setBadge(int count) async {
    try {
      final supported = await AppBadgePlus.isSupported();
      if (!supported) {
        AppLogger().debug(
          'PushNotificationService: badge not supported on this launcher — skipping',
        );
        return;
      }
      await AppBadgePlus.updateBadge(count < 0 ? 0 : count);
      AppLogger().debug('PushNotificationService: badge set to $count');
    } catch (e) {
      AppLogger().warning(
        'PushNotificationService: badge update failed ($count) — $e',
      );
    }
  }

  // Background isolate: no app state exists here, so this is self-contained.
  static Future<void> _refreshBadgeInBackground() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }

      final token = await SecureStorageService.getAccessToken();
      if (token == null) {
        AppLogger().debug(
          'PushNotificationService: no access token in background isolate — '
          'skipping unread-count refresh',
        );
        return;
      }

      // Standalone copy of AppConfig's env logic (it can't init twice).
      const envFromDefine = String.fromEnvironment('ENV');
      final isProd = envFromDefine.isNotEmpty
          ? envFromDefine == 'prod'
          : kReleaseMode;
      final baseUrl = isProd
          ? 'https://api.fwzesports.com/api/v1'
          : 'https://api.glesports.dev/api/v1';

      final dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );

      final response = await dio.get(ApiEndpoints.notificationsUnreadCount);
      final body = response.data as Map<String, dynamic>;
      final data = body['data'] as Map<String, dynamic>? ?? {};
      final count = data['count'] as int? ?? 0;

      await _setBadge(count);
    } catch (e) {
      AppLogger().warning(
        'PushNotificationService: background unread-count refresh failed — $e',
      );
    }
  }
}
