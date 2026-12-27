import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// "What happens next" callout on the switch confirm step; the payment-fail
/// bullet shows only when a payment is involved.
class ConfirmSwitchInfoCard extends StatelessWidget {
  final bool includePaymentFailBullet;

  const ConfirmSwitchInfoCard({
    super.key,
    required this.includePaymentFailBullet,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    final bg = context.eventColorOr((p) => p.statusInfoFg, fwz: () => context.appColors.info).withValues(alpha: 0.14);
    final border = context.eventColorOr((p) => p.statusInfoFg, fwz: () => context.appColors.info);
    final text = context.eventColorOr((p) => p.statusInfoFg, fwz: () => context.appColors.info);

    final bullets = [
      l10n.confirmSwitchWhatsNextOld,
      l10n.confirmSwitchWhatsNextNew,
      if (includePaymentFailBullet) l10n.confirmSwitchWhatsNextPaymentFail,
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: context.eventColorOr((p) => p.statusInfoFg, fwz: () => context.appColors.info).withValues(alpha: 0.16),
              borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 12),
            ),
            child: Center(
              child: PhosphorIcon(
                PhosphorIconsBold.info,
                size: 22.r,
                color: border,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.confirmSwitchWhatsNextTitle,
                  style: context.eventText.or(EventTextKind.labelMd, fwz: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.sp,
                    color: text,
                  ))?.copyWith(color: context.eventColorOr((p) => p.textPrimary, fwz: () => text)),
                ),
                SizedBox(height: 4.h),
                for (final b in bullets)
                  Padding(
                    padding: EdgeInsets.only(top: 2.h),
                    child: Text(
                      '\u2022 $b',
                      style: context.eventText.or(EventTextKind.bodySm, fwz: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12.sp,
                        color: text,
                        height: 1.5,
                      ))?.copyWith(color: text),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
