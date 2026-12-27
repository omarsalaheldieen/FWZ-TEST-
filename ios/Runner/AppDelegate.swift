import Firebase
import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Firebase — must be first
    FirebaseApp.configure()

    // APNs / push notification delegate
    UNUserNotificationCenter.current().delegate = self

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // UIScene lifecycle (Flutter 3.41+ default, required by Apple after iOS 26):
  // plugins register on the implicit engine here, not in didFinishLaunching.
  // Without this, plugin method/pigeon channels (e.g. firebase_core's
  // initializeCore) have no native handler and Dart calls fail with a
  // channel-error. See docs.flutter.dev/release/breaking-changes/uiscenedelegate
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "GameScreen") {
      GameViewController.register(with: registrar)
    }
  }

  // Info.plist keeps an iPhone upright; only the game screen may turn it
  func application(
    _ application: UIApplication,
    supportedInterfaceOrientationsFor window: UIWindow?
  ) -> UIInterfaceOrientationMask {
    GameViewController.current == nil
      ? application.supportedInterfaceOrientations(for: window) : .allButUpsideDown
  }

  // ─── APNs token forwarding to Firebase ────────────────────────────────────

  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    Messaging.messaging().apnsToken = deviceToken
    super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
  }

  override func application(
    _ application: UIApplication,
    didFailToRegisterForRemoteNotificationsWithError error: Error
  ) {
    print("[APNs] Failed to register: \(error.localizedDescription)")
  }
}

// Paymob native SDK bridging is now handled internally by the
// flutter_paymob_sdk plugin (PaymobAccept/flutter_sdk) — the previous
// custom PaymobSDKDelegate extension + SceneDelegate MethodChannel bridge
// have been removed.
