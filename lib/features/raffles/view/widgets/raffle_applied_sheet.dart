import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/raffle/raffle_model.dart';
import 'package:fwz/features/raffles/model/raffle_display.dart';
import 'package:fwz/features/raffles/view/raffle_detail_sheet.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// "You're In!" sheet after any successful raffle entry (apply or scan):
/// prize count, time left and a button to this raffle's detail sheet.
Future<void> showRaffleAppliedSheet(
  BuildContext context, {
  required RaffleModel raffle,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _RaffleAppliedSheet(raffle: raffle),
  );
}

class _RaffleAppliedSheet extends StatelessWidget {
  final RaffleModel raffle;

  const _RaffleAppliedSheet({required this.raffle});

  /// "Ends in 5h", like the row card's chip; null when there's nothing to
  /// count down to.
  String? _endsInLabel(AppLocalizations l10n) {
    if (!raffle.isOpen) return null;
    final remaining = raffleTimeRemaining(raffle.applyEndAt);
    if (remaining == null) return null;
    return l10n.raffleEndsIn(raffleDurationLabel(remaining, l10n));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final primary = context.eventColors.actionPrimaryBg;
    final sheetBg = context.eventColors.bgCanvas;
    final border = context.eventColors.borderDefault;
    final titleColor = context.eventColors.textPrimary;
    final subText = context.eventColors.textSecondary;
    final endsIn = _endsInLabel(l10n);

    return Container(
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: context.eventRadii.top(EventRadiusToken.xxl),
        border: Border(top: BorderSide(color: border.withValues(alpha: 0.4))),
      ),
      padding: EdgeInsets.only(
        left: 25.w,
        right: 25.w,
        top: 12.h,
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: AppSafeArea(
        top: true,
        pinnedButton: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(bottom: 20.h),
              decoration: BoxDecoration(
                color: border.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),

            Container(
              width: 96.r,
              height: 96.r,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.12),
                borderRadius: context.eventRadii.full,
              ),
              child: Center(
                child: PhosphorIcon(
                  PhosphorIconsBold.checkCircle,
                  size: 64.r,
                  color: primary,
                ),
              ),
            ),
            SizedBox(height: 10.h),

            Text(
              l10n.raffleAppliedSheetTitle,
              textAlign: TextAlign.center,
              style: context.eventText
                  .style(EventTextKind.displayMd)
                  .copyWith(color: titleColor),
            ),
            SizedBox(height: 5.h),

            Text(
              l10n.raffleAppliedSheetSubtitle(raffle.title),
              textAlign: TextAlign.center,
              style: context.eventText
                  .style(EventTextKind.bodyLg)
                  .copyWith(color: subText),
            ),
            SizedBox(height: 14.h),

            // Prize count and time left, worded like the row card's chips
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MetaChip(
                  icon: PhosphorIconsRegular.gift,
                  label: l10n.rafflePrizesCount(raffle.prizeCount),
                  color: primary,
                ),
                if (endsIn != null) ...[
                  SizedBox(width: 16.w),
                  _MetaChip(
                    icon: PhosphorIconsRegular.clockCountdown,
                    label: endsIn,
                    color: primary,
                  ),
                ],
              ],
            ),
            SizedBox(height: 10.h),

            Text(
              l10n.raffleAppliedSheetBody,
              textAlign: TextAlign.center,
              style: context.eventText
                  .style(EventTextKind.bodyLg)
                  .copyWith(color: subText),
            ),
            SizedBox(height: 24.h),

            CustomButton(
              text: l10n.raffleAppliedSheetViewButton,
              // Opens this raffle's detail sheet, not the raffles list
              onPressed: () {
                Navigator.of(context).pop();
                RaffleDetailSheet.show(context, raffleId: raffle.id);
              },
            ),
            SizedBox(height: 10.h),
            CustomButton(
              text: l10n.close,
              buttonColor: Colors.transparent,
              textColor: titleColor,
              borderColor: primary,
              onPressed: () => Navigator.of(context).pop(),
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MetaChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PhosphorIcon(icon, size: 14.r, color: color),
        SizedBox(width: 4.w),
        Text(
          label,
          style: context.eventText
              .style(EventTextKind.bodySm)
              .copyWith(color: context.eventColors.textSecondary),
        ),
      ],
    );
  }
}

/// Re-apply of a raffle already entered today (ALREADY_APPLIED_TODAY): the
/// same blue sheet as the quests one, instead of "You're In!".
Future<void> showRaffleAlreadyAppliedSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _RaffleAlreadyAppliedSheet(),
  );
}

class _RaffleAlreadyAppliedSheet extends StatelessWidget {
  const _RaffleAlreadyAppliedSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: context.eventColors.bgCanvas,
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
                color: context.eventColors.bgSurfaceRaised,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 20.h),
            Container(
              width: 96.r,
              height: 96.r,
              decoration: BoxDecoration(
                color: context.eventColors.statusInfoBg,
                borderRadius: context.eventRadii.full,
              ),
              child: Icon(
                PhosphorIconsBold.calendarCheck,
                size: 48.r,
                color: context.eventColors.statusInfoFg,
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              l10n.raffleAlreadyAppliedSheetTitle,
              textAlign: TextAlign.center,
              style: context.eventText
                  .style(EventTextKind.displaySm)
                  .copyWith(color: context.eventColors.textPrimary),
            ),
            SizedBox(height: 8.h),
            Text(
              l10n.raffleAlreadyAppliedSheetBody,
              textAlign: TextAlign.center,
              style: context.eventText
                  .style(EventTextKind.bodyLg)
                  .copyWith(color: context.eventColors.textSecondary),
            ),
            SizedBox(height: 28.h),
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.eventColors.statusInfoFg,
                  foregroundColor: context.eventColors.textOnPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: context.eventRadii.md,
                  ),
                  elevation: 0,
                ),
                child: Text(
                  l10n.operateSheetCloseButton,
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
