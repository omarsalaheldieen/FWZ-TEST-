import 'package:fwz/core/services/analytics/activations_analytics.dart';
import 'package:fwz/core/services/analytics/analytics_dispatcher.dart';
import 'package:fwz/core/services/analytics/auth_analytics.dart';
import 'package:fwz/core/services/analytics/cart_analytics.dart';
import 'package:fwz/core/services/analytics/code_push_analytics.dart';
import 'package:fwz/core/services/analytics/engagement_analytics.dart';
import 'package:fwz/core/services/analytics/identity_analytics.dart';
import 'package:fwz/core/services/analytics/payment_analytics.dart';
import 'package:fwz/core/services/analytics/quests_analytics.dart';
import 'package:fwz/core/services/analytics/raffles_analytics.dart';
import 'package:fwz/core/services/analytics/realtime_lifecycle_analytics.dart';
import 'package:fwz/core/services/analytics/staff_analytics.dart';
import 'package:fwz/core/services/analytics/tickets_analytics.dart';

/// Product analytics facade (Firebase + PostHog). No PII in events; only
/// PostHog's identify() gets the username. Call clearUser() on logout.
class AnalyticsService {
  AnalyticsService._();

  // Init
  /// Enable analytics collection and bring both backends up. Call from
  /// AppBootstrap before any events are logged.
  static Future<void> init() => AnalyticsDispatcher.init();

  // Identity
  static Future<void> setUser({
    required String userId,
    String? username,
    String? country,
    String? accountType,
    String? appVersion,
  }) => IdentityAnalytics.setUser(
    userId: userId,
    username: username,
    country: country,
    accountType: accountType,
    appVersion: appVersion,
  );

  static Future<void> clearUser() => IdentityAnalytics.clearUser();

  static Future<void> setUserLanguage(String languageCode) =>
      IdentityAnalytics.setUserLanguage(languageCode);

  // Screens
  static Future<void> logScreenView(String screenName) =>
      EngagementAnalytics.logScreenView(screenName);

  // Auth
  static Future<void> logLogin() => AuthAnalytics.logLogin();

  static Future<void> logSignUp() => AuthAnalytics.logSignUp();

  static Future<void> logLogout() => AuthAnalytics.logLogout();

  static Future<void> logPasswordReset() => AuthAnalytics.logPasswordReset();

  static Future<void> logPasswordChanged() =>
      AuthAnalytics.logPasswordChanged();

  static Future<void> logAccountDeleted() => AuthAnalytics.logAccountDeleted();

  static Future<void> logOtpSent({
    required String channel,
    required String otpContext,
  }) => AuthAnalytics.logOtpSent(channel: channel, otpContext: otpContext);

  static Future<void> logOtpVerified({
    required String channel,
    required String otpContext,
  }) => AuthAnalytics.logOtpVerified(channel: channel, otpContext: otpContext);

  static Future<void> logOtpFailed({
    required String channel,
    required String otpContext,
  }) => AuthAnalytics.logOtpFailed(channel: channel, otpContext: otpContext);

  static Future<void> logOtpResent({
    required String channel,
    required String otpContext,
  }) => AuthAnalytics.logOtpResent(channel: channel, otpContext: otpContext);

  // Engagement
  static Future<void> logOnboardingCompleted() =>
      EngagementAnalytics.logOnboardingCompleted();

  static Future<void> logOnboardingSkipped({required int atPage}) =>
      EngagementAnalytics.logOnboardingSkipped(atPage: atPage);

  static Future<void> logTabSwitched({required String tab}) =>
      EngagementAnalytics.logTabSwitched(tab: tab);

  static Future<void> logQrOpened() => EngagementAnalytics.logQrOpened();

  static Future<void> logProfileUpdated({required String field}) =>
      EngagementAnalytics.logProfileUpdated(field: field);

  static Future<void> logContactChanged({required String type}) =>
      EngagementAnalytics.logContactChanged(type: type);

  static Future<void> logDeviceRemoved() =>
      EngagementAnalytics.logDeviceRemoved();

  static Future<void> logLanguageChange({required String languageCode}) =>
      EngagementAnalytics.logLanguageChange(languageCode: languageCode);

  static Future<void> logThemeChanged({required String theme}) =>
      EngagementAnalytics.logThemeChanged(theme: theme);

  /// The OS review prompt was requested; not proof the user rated the app.
  static Future<void> logAppReviewRequested() =>
      EngagementAnalytics.logAppReviewRequested();

  static Future<void> logAppReviewSkipped({required String reason}) =>
      EngagementAnalytics.logAppReviewSkipped(reason: reason);

  // Code push
  static Future<void> logCodePushDownloaded({
    required int patchNumber,
    required String track,
    int? downloadMs,
  }) => CodePushAnalytics.logDownloaded(
    patchNumber: patchNumber,
    track: track,
    downloadMs: downloadMs,
  );

  static Future<void> logCodePushFailed({
    required String stage,
    required String reason,
    required String track,
  }) => CodePushAnalytics.logFailed(stage: stage, reason: reason, track: track);

  static Future<void> logCodePushPromptShown({
    required int patchNumber,
    required bool critical,
  }) => CodePushAnalytics.logPromptShown(
    patchNumber: patchNumber,
    critical: critical,
  );

  static Future<void> logCodePushRestartTapped({required int patchNumber}) =>
      CodePushAnalytics.logRestartTapped(patchNumber: patchNumber);

  // Tickets
  static Future<void> logTicketPageViewed() =>
      TicketsAnalytics.logTicketPageViewed();

  static Future<void> logTicketDetailOpened({
    required String ticketId,
    required String ticketName,
    required String tierId,
    required String tierName,
    required double price,
    required String currency,
  }) => TicketsAnalytics.logTicketDetailOpened(
    ticketId: ticketId,
    ticketName: ticketName,
    tierId: tierId,
    tierName: tierName,
    price: price,
    currency: currency,
  );

  static Future<void> logTicketAddedToCart({
    required String ticketId,
    required String ticketName,
    required String tierId,
    required String tierName,
    required double price,
    required String currency,
    required int quantityAfter,
  }) => TicketsAnalytics.logTicketAddedToCart(
    ticketId: ticketId,
    ticketName: ticketName,
    tierId: tierId,
    tierName: tierName,
    price: price,
    currency: currency,
    quantityAfter: quantityAfter,
  );

  static Future<void> logTicketRemovedFromCart({
    required String ticketId,
    required String ticketName,
    required String tierId,
    required String tierName,
    required double price,
    required String currency,
    required int quantityAfter,
  }) => TicketsAnalytics.logTicketRemovedFromCart(
    ticketId: ticketId,
    ticketName: ticketName,
    tierId: tierId,
    tierName: tierName,
    price: price,
    currency: currency,
    quantityAfter: quantityAfter,
  );

  // Cart
  static Future<void> logCartViewed({
    required int itemCount,
    required double subtotal,
    required String currency,
  }) => CartAnalytics.logCartViewed(
    itemCount: itemCount,
    subtotal: subtotal,
    currency: currency,
  );

  static Future<void> logCartCheckoutStarted({
    required int itemCount,
    required double subtotal,
    required String currency,
  }) => CartAnalytics.logCartCheckoutStarted(
    itemCount: itemCount,
    subtotal: subtotal,
    currency: currency,
  );

  static Future<void> logCartItemAdded({
    required String ticketId,
    required String ticketName,
    required String tierName,
    required double unitPrice,
    required String currency,
    required int quantityAfter,
  }) => CartAnalytics.logCartItemAdded(
    ticketId: ticketId,
    ticketName: ticketName,
    tierName: tierName,
    unitPrice: unitPrice,
    currency: currency,
    quantityAfter: quantityAfter,
  );

  static Future<void> logCartItemRemoved({
    required String ticketId,
    required String ticketName,
    required String tierName,
    required double unitPrice,
    required String currency,
    required int quantityAfter,
  }) => CartAnalytics.logCartItemRemoved(
    ticketId: ticketId,
    ticketName: ticketName,
    tierName: tierName,
    unitPrice: unitPrice,
    currency: currency,
    quantityAfter: quantityAfter,
  );

  // Payment
  static Future<void> logPaymentStarted({
    required double amount,
    required String currency,
  }) => PaymentAnalytics.logPaymentStarted(amount: amount, currency: currency);

  static Future<void> logPaymentSuccess({
    required double amount,
    required String currency,
  }) => PaymentAnalytics.logPaymentSuccess(amount: amount, currency: currency);

  static Future<void> logPaymentFailed({
    required double amount,
    required String currency,
  }) => PaymentAnalytics.logPaymentFailed(amount: amount, currency: currency);

  static Future<void> logPaymentPaidButOrderNotConfirmed({
    required double amount,
    required String currency,
  }) => PaymentAnalytics.logPaymentPaidButOrderNotConfirmed(
    amount: amount,
    currency: currency,
  );

  // Staff scans
  static Future<void> logStaffActionSelected({required String action}) =>
      StaffAnalytics.logStaffActionSelected(action: action);

  static Future<void> logScanOpened() => StaffAnalytics.logScanOpened();

  static Future<void> logScanSuccess() => StaffAnalytics.logScanSuccess();

  static Future<void> logScanFailed({required String reason}) =>
      StaffAnalytics.logScanFailed(reason: reason);

  static Future<void> logFeatureScanOpened() =>
      StaffAnalytics.logFeatureScanOpened();

  static Future<void> logFeatureScanSuccess() =>
      StaffAnalytics.logFeatureScanSuccess();

  static Future<void> logFeatureScanFailed({required String reason}) =>
      StaffAnalytics.logFeatureScanFailed(reason: reason);

  // Realtime & app lifecycle
  static Future<void> logSocketConnected() =>
      RealtimeLifecycleAnalytics.logSocketConnected();

  static Future<void> logSocketDisconnected({required String reason}) =>
      RealtimeLifecycleAnalytics.logSocketDisconnected(reason: reason);

  static Future<void> logAppBackgrounded() =>
      RealtimeLifecycleAnalytics.logAppBackgrounded();

  static Future<void> logAppResumed() =>
      RealtimeLifecycleAnalytics.logAppResumed();

  // Activations
  static Future<void> logActivationJoined({required String activationId}) =>
      ActivationsAnalytics.logActivationJoined(activationId: activationId);

  static Future<void> logActivationLeft({required String activationId}) =>
      ActivationsAnalytics.logActivationLeft(activationId: activationId);

  // Raffles
  static Future<void> logRaffleApplied({required String raffleId}) =>
      RafflesAnalytics.logRaffleApplied(raffleId: raffleId);

  static Future<void> logRaffleScanOpened() =>
      RafflesAnalytics.logRaffleScanOpened();

  static Future<void> logRaffleScanSuccess({required String raffleId}) =>
      RafflesAnalytics.logRaffleScanSuccess(raffleId: raffleId);

  static Future<void> logRaffleScanFailed({required String reason}) =>
      RafflesAnalytics.logRaffleScanFailed(reason: reason);

  // Quests
  static Future<void> logQuestOpened({required String questId}) =>
      QuestsAnalytics.logQuestOpened(questId: questId);

  static Future<void> logQuestScanOpened() =>
      QuestsAnalytics.logQuestScanOpened();

  static Future<void> logQuestScanSuccess({required String questId}) =>
      QuestsAnalytics.logQuestScanSuccess(questId: questId);

  static Future<void> logQuestScanFailed({required String reason}) =>
      QuestsAnalytics.logQuestScanFailed(reason: reason);

  static Future<void> logQuestClaimed({
    required String questId,
    required int score,
  }) => QuestsAnalytics.logQuestClaimed(questId: questId, score: score);
}
