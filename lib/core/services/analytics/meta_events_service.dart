import 'dart:io' show Platform;

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:fwz/core/config/app_config.dart';
import 'package:fwz/core/services/logger/log.dart';

/// Meta App Events (ad attribution), separate from product analytics.
/// Standard fb_mobile_* events where possible, no PII, never throws.
class MetaEventsService {
  MetaEventsService._();

  static final FacebookAppEvents _fb = FacebookAppEvents();

  /// True once [init] has run (guards against a double init).
  static bool _initialised = false;
  static bool get isInitialised => _initialised;

  /// Last known tracking consent (iOS ATT; always true on Android).
  static bool _trackingEnabled = !Platform.isIOS;
  static bool get trackingEnabled => _trackingEnabled;

  // Dev-only console tracer, printed before each SDK call
  static const String _cReset = '\x1B[0m';
  static const String _cBadge =
      '\x1B[45m\x1B[97m\x1B[1m'; // magenta bg, white bold
  static const String _cName = '\x1B[95m\x1B[1m'; // bright magenta bold
  static const String _cDim = '\x1B[90m'; // grey
  static const String _cOk = '\x1B[92m'; // bright green
  static const String _cErr = '\x1B[91m'; // bright red

  static void _trace(String event, [Map<String, Object?>? params]) {
    if (!AppConfig.isDev) return;
    final body = (params == null || params.isEmpty)
        ? ''
        : ' $_cDim${params.entries.map((e) => '${e.key}=${e.value}').join(' · ')}$_cReset';
    log.info('$_cBadge META ▶ $_cReset $_cName$event$_cReset$body');
  }

  static void _traceState(String message, {bool ok = true}) {
    if (!AppConfig.isDev) return;
    final colour = ok ? _cOk : _cErr;
    log.info('$_cBadge META ▶ $_cReset $colour$message$_cReset');
  }

  /// Single path for every event: trace, call the SDK, report failures.
  static Future<void> _send(
    String event,
    Map<String, Object?> params,
    Future<void> Function() call,
  ) async {
    _trace(event, params);
    try {
      await call();
    } catch (e, st) {
      _traceState('FAILED $event — $e', ok: false);
      log.error('[MetaEventsService] $event failed', e, st);
    }
  }

  // Init (once, before any event)
  /// Starts the SDK. On iOS, advertiser tracking must match the current ATT
  /// status before activateApp() (the install/session event).
  static Future<void> init() async {
    if (_initialised) return;
    try {
      // Automatic events; required for install attribution.
      await _fb.setAutoLogAppEventsEnabled(true);

      _trackingEnabled = await _resolveTrackingStatus();
      await _fb.setAdvertiserIdCollectionEnabled(_trackingEnabled);

      // Verbose SDK logs in dev only.
      if (AppConfig.isDev) {
        await _fb.setDebugLoggingEnabled(true);
      }

      await _fb.activateApp();
      _initialised = true;

      // Echo the App ID from native config (null means the wiring is wrong).
      final appId = await _fb.getApplicationId();
      _traceState(
        'initialised · appId=$appId · tracking=$_trackingEnabled '
        '· platform=${Platform.isIOS ? 'iOS' : 'Android'}',
      );
    } catch (e, st) {
      _traceState('INIT FAILED — $e', ok: false);
      log.error('[MetaEventsService] init failed', e, st);
    }
  }

  /// Current ATT authorization, without prompting. Android always true.
  static Future<bool> _resolveTrackingStatus() async {
    if (!Platform.isIOS) return true;
    try {
      final status = await AppTrackingTransparency.trackingAuthorizationStatus;
      return status == TrackingStatus.authorized;
    } catch (_) {
      return false;
    }
  }

  // iOS App Tracking Transparency
  /// Shows the iOS ATT prompt once and applies the answer. Never call it with
  /// the push prompt: iOS shows one system dialog at a time.
  static Future<void> requestTrackingConsent() async {
    if (!Platform.isIOS) return;
    try {
      final current = await AppTrackingTransparency.trackingAuthorizationStatus;
      if (current == TrackingStatus.notDetermined) {
        _traceState('ATT prompt — showing');
        await AppTrackingTransparency.requestTrackingAuthorization();
      } else {
        _traceState('ATT already answered — $current');
      }

      _trackingEnabled = await _resolveTrackingStatus();
      await _fb.setAdvertiserIdCollectionEnabled(_trackingEnabled);
      _traceState(
        'ATT resolved · advertiserTracking=$_trackingEnabled',
        ok: _trackingEnabled,
      );
    } catch (e, st) {
      _traceState('ATT FAILED — $e', ok: false);
      log.error('[MetaEventsService] ATT request failed', e, st);
    }
  }

  // Identity
  /// Links the opaque backend user id (not PII) to later events.
  static Future<void> setUserId(String userId) =>
      _send('setUserID', {'user_id': userId}, () => _fb.setUserID(userId));

  /// Clears identity; required on every logout (the SDK persists the id).
  static Future<void> clearUser() => _send('clearUserID', {}, () async {
    await _fb.clearUserID();
    await _fb.clearUserData();
  });

  // Auth funnel
  /// Standard fb_mobile_complete_registration; signup only (one per user).
  static Future<void> logCompletedRegistration() => _send(
    'fb_mobile_complete_registration',
    {'method': 'email'},
    () => _fb.logCompletedRegistration(registrationMethod: 'email'),
  );

  /// Custom login event (Meta has no standard one; not for optimization).
  static Future<void> logLogin() =>
      _send('fwz_login', {}, () => _fb.logEvent(name: 'fwz_login'));

  // Purchase funnel
  /// Meta standard `fb_mobile_content_view` — a ticket's detail sheet opened.
  static Future<void> logViewContent({
    required String ticketId,
    required String ticketName,
    required double price,
    required String currency,
  }) => _send(
    'fb_mobile_content_view',
    {'id': ticketId, 'name': ticketName, 'price': price, 'currency': currency},
    () => _fb.logViewContent(
      id: ticketId,
      type: 'ticket',
      currency: currency,
      price: price,
      content: {'id': ticketId, 'quantity': 1, 'item_price': price},
      parameters: {'content_name': ticketName},
    ),
  );

  /// Meta standard `fb_mobile_add_to_cart`.
  static Future<void> logAddToCart({
    required String ticketId,
    required String ticketName,
    required double price,
    required String currency,
  }) => _send(
    'fb_mobile_add_to_cart',
    {'id': ticketId, 'name': ticketName, 'price': price, 'currency': currency},
    () => _fb.logAddToCart(
      id: ticketId,
      type: 'ticket',
      currency: currency,
      price: price,
      content: {'id': ticketId, 'quantity': 1, 'item_price': price},
      parameters: {'content_name': ticketName},
    ),
  );

  /// Meta standard `fb_mobile_initiated_checkout`.
  static Future<void> logInitiatedCheckout({
    required double totalPrice,
    required String currency,
    required int numItems,
  }) => _send(
    'fb_mobile_initiated_checkout',
    {'total': totalPrice, 'currency': currency, 'items': numItems},
    () => _fb.logInitiatedCheckout(
      totalPrice: totalPrice,
      currency: currency,
      contentType: 'ticket',
      numItems: numItems,
      paymentInfoAvailable: false,
    ),
  );

  /// Meta standard `fb_mobile_add_payment_info` — the Paymob SDK is about to
  /// open with valid credentials. Not a purchase; a funnel step.
  static Future<void> logAddedPaymentInfo({required String currency}) => _send(
    'fb_mobile_add_payment_info',
    {'currency': currency},
    () => _fb.logAddedPaymentInfo(parameters: {'fb_currency': currency}),
  );

  /// Standard fb_mobile_purchase, only after verify-payment succeeds.
  /// [orderId] allows deduplication with server-side reporting.
  static Future<void> logPurchase({
    required double amount,
    required String currency,
    String? orderId,
  }) => _send(
    'fb_mobile_purchase',
    {'amount': amount, 'currency': currency, 'order_id': orderId ?? '—'},
    () async {
      await _fb.logPurchase(
        amount: amount,
        currency: currency,
        parameters: {
          'fb_content_type': 'ticket',
          if (orderId != null && orderId.isNotEmpty) 'fb_order_id': orderId,
        },
      );
      if (AppConfig.isDev) await _fb.flush();
    },
  );

  /// Custom — failed payments carry no Meta standard event. Reporting only.
  static Future<void> logPaymentFailed({required String currency}) => _send(
    'fwz_payment_failed',
    {'currency': currency},
    () => _fb.logEvent(
      name: 'fwz_payment_failed',
      parameters: {'fb_currency': currency},
    ),
  );

  /// Custom: the Tickets list opened (content_view is for a single ticket).
  static Future<void> logTicketsPageViewed() => _send(
    'fwz_tickets_page_viewed',
    {},
    () => _fb.logEvent(name: 'fwz_tickets_page_viewed'),
  );

  /// Custom: the profile became complete (first + last name), fired once.
  /// Same rule as CartViewModel.ensureProfileComplete().
  static Future<void> logProfileCompleted() => _send(
    'fwz_profile_completed',
    {},
    () => _fb.logEvent(name: 'fwz_profile_completed'),
  );

  /// Custom: checkout was blocked by the complete-your-profile gate.
  static Future<void> logCheckoutProfileGate() => _send(
    'fwz_checkout_profile_gate',
    {},
    () => _fb.logEvent(name: 'fwz_checkout_profile_gate'),
  );

  // Debug helpers
  /// Forces any queued events to the server immediately. The SDK batches by
  /// default, so Test Events can look empty even when logging works.
  static Future<void> flush() => _send('flush', {}, () => _fb.flush());
}
