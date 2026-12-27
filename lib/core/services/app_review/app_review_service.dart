import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:fwz/core/storage/app_storage.dart';
import 'package:in_app_review/in_app_review.dart';

/// Native in-app review prompt, asked at most once per install (the OS
/// never tells the app whether the user rated). Never throws.
class AppReviewService {
  AppReviewService._();

  /// Call after a real success moment, never from a "rate us" button (use
  /// openStoreListing for that). Skips once a request was handed off.
  static Future<void> maybeRequestReview() async {
    try {
      if (AppStorage.getHasHandledReviewRequest()) {
        log.info(
          '[AppReviewService] Skipped — already handed off to the OS review flow once before',
        );
        await AnalyticsService.logAppReviewSkipped(reason: 'already_handled');
        return;
      }

      final inAppReview = InAppReview.instance;
      if (!await inAppReview.isAvailable()) {
        log.info(
          '[AppReviewService] Skipped — review prompt not available on this device',
        );
        await AnalyticsService.logAppReviewSkipped(reason: 'unavailable');
        return;
      }

      await inAppReview.requestReview();
      await AppStorage.setHasHandledReviewRequest();
      log.info(
        '[AppReviewService] Requested native review prompt (OS enforces its own quota on top of this)',
      );
      await AnalyticsService.logAppReviewRequested();
    } catch (e, st) {
      // Never let a broken review prompt affect the calling success flow.
      log.error('[AppReviewService] maybeRequestReview failed', e, st);
      try {
        await AnalyticsService.logAppReviewSkipped(reason: 'error');
      } catch (_) {}
    }
  }
}
