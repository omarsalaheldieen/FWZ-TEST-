import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/quests/view/widgets/quests_style.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Scan success: "{score} points are ready to be claimed".
Future<void> showQuestScanSuccessSheet(
  BuildContext context, {
  required int score,
}) {
  final l10n = AppLocalizations.of(context)!;
  final p = context.eventColors;
  return _showQuestResultSheet(
    context,
    icon: PhosphorIconsBold.checkCircle,
    iconSize: 64,
    iconBg: p.statusSuccessBg,
    iconFg: p.statusSuccessFg,
    title: l10n.questScanSuccessTitle,
    titleSize: 28,
    body: l10n.questScanSuccessBody(score),
    buttonText: l10n.close,
  );
}

/// Scan failure with the mapped error message.
Future<void> showQuestScanErrorSheet(
  BuildContext context, {
  required String message,
}) {
  final l10n = AppLocalizations.of(context)!;
  final p = context.eventColors;
  return _showQuestResultSheet(
    context,
    icon: PhosphorIconsBold.xCircle,
    iconBg: p.statusDangerBg,
    iconFg: p.statusDangerFg,
    title: l10n.scanResultFailureTitle,
    body: message,
  );
}

/// Claim failed with SCORE_PAUSED (an admin paused scoring).
Future<void> showQuestClaimPausedSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  final p = context.eventColors;
  return _showQuestResultSheet(
    context,
    icon: PhosphorIconsBold.pauseCircle,
    iconBg: p.statusWarningBg,
    iconFg: p.statusWarningFg,
    title: l10n.questClaimPausedTitle,
    body: l10n.questClaimPausedBody,
  );
}

/// Re-scan of a quest already completed today (ALREADY_COMPLETED_TODAY).
Future<void> showQuestScanAlreadyCompletedSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  final p = context.eventColors;
  return _showQuestResultSheet(
    context,
    icon: PhosphorIconsBold.calendarCheck,
    iconBg: p.statusInfoBg,
    iconFg: p.statusInfoFg,
    title: l10n.questScanAlreadyCompletedTitle,
    body: l10n.questScanAlreadyCompletedBody,
  );
}

Future<void> _showQuestResultSheet(
  BuildContext context, {
  required IconData icon,
  double iconSize = 48,
  required Color iconBg,
  required Color iconFg,
  required String title,
  double titleSize = 24,
  required String body,
  String? buttonText,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _QuestResultSheet(
      icon: icon,
      iconSize: iconSize,
      iconBg: iconBg,
      iconFg: iconFg,
      title: title,
      titleSize: titleSize,
      body: body,
      buttonText: buttonText,
    ),
  );
}

/// Quest result: tinted icon badge, headline, body and an orange Close.
class _QuestResultSheet extends StatelessWidget {
  final IconData icon;
  final double iconSize;
  final Color iconBg;
  final Color iconFg;
  final String title;
  final double titleSize;
  final String body;
  final String? buttonText;

  const _QuestResultSheet({
    required this.icon,
    required this.iconSize,
    required this.iconBg,
    required this.iconFg,
    required this.title,
    required this.titleSize,
    required this.body,
    this.buttonText,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.eventColors;

    return Container(
      decoration: BoxDecoration(
        color: p.bgCanvas,
        borderRadius: context.eventRadii.top(EventRadiusToken.xxl),
      ),
      padding: EdgeInsets.fromLTRB(32.w, 12.h, 32.w, 8.h),
      child: AppSafeArea(
        top: true,
        pinnedButton: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(bottom: 12.h),
              decoration: BoxDecoration(
                color: p.bgSurfaceRaised,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 20.h),
            Container(
              width: 96.r,
              height: 96.r,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: context.eventRadii.full,
              ),
              child: Center(
                child: PhosphorIcon(icon, size: iconSize.r, color: iconFg),
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: questsHeadline(context, size: titleSize),
            ),
            SizedBox(height: 8.h),
            Text(
              body,
              textAlign: TextAlign.center,
              style: context.eventText
                  .style(EventTextKind.bodyLg)
                  .copyWith(color: p.textSecondary),
            ),
            SizedBox(height: 28.h),
            SizedBox(
              width: double.infinity,
              height: 56.h,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: p.actionPrimaryBg,
                  foregroundColor: p.textOnPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: context.eventRadii.md,
                  ),
                  elevation: 0,
                ),
                child: Text(
                  buttonText ?? l10n.operateSheetCloseButton,
                  style: context.eventText.style(EventTextKind.buttonLg),
                ),
              ),
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }
}
