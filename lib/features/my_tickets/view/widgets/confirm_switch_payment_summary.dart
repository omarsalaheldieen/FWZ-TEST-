import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Switch confirm "Payment Summary": original and new prices, the
/// difference, then a no-payment callout or a pay-the-difference note.
class ConfirmSwitchPaymentSummary extends StatelessWidget {
  final String originalPrice;
  final String newPrice;
  final String difference;
  final String currency;
  final bool isFree;

  const ConfirmSwitchPaymentSummary({
    super.key,
    required this.originalPrice,
    required this.newPrice,
    required this.difference,
    required this.currency,
    required this.isFree,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final border = context.eventColorOr((p) => p.borderDefault, fwz: () => context.appColors.panelBorder);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: context.eventColorOr((p) => p.bgCanvas, fwz: () => theme.scaffoldBackgroundColor),
        borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.confirmSwitchPaymentSummaryTitle,
            style: context.eventText.or(EventTextKind.badgeWide, fwz: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 16.sp,
            ))?.copyWith(color: context.appColors.isFwz ? null : context.eventColors.textTertiary),
          ),
          SizedBox(height: 14.h),
          _Row(
            label: l10n.confirmSwitchOriginalPrice,
            value: '$currency $originalPrice',
          ),
          SizedBox(height: 10.h),
          _Row(label: l10n.confirmSwitchNewPrice, value: '$currency $newPrice'),
          SizedBox(height: 14.h),
          Divider(color: border, height: 1),
          SizedBox(height: 14.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: context.eventColorOr((p) => p.bgSurfaceRaised, fwz: () => context.appColors.tile),
              borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 12),
              border: Border.all(color: border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.confirmSwitchDifferenceToPay,
                  style: context.eventText.or(EventTextKind.bodyMd, fwz: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 16.sp,
                  ))?.copyWith(color: context.appColors.isFwz ? null : context.eventColors.textSecondary),
                ),
                Text(
                  '$currency $difference',
                  style: context.eventText.or(EventTextKind.displaySm, fwz: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    fontSize: 24.sp,
                    color: Theme.of(context).colorScheme.primary,
                  ))?.copyWith(color: context.eventColorOr((p) => p.textAccent, fwz: () => Theme.of(context).colorScheme.primary)),
                ),
              ],
            ),
          ),
          if (isFree) ...[
            SizedBox(height: 14.h),
            _NoPaymentCard(l10n: l10n, isDark: isDark),
          ] else ...[
            SizedBox(height: 10.h),
            Row(
              children: [
                PhosphorIcon(
                  PhosphorIconsFill.info,
                  size: 14.r,
                  color: context.eventColorOr((p) => p.statusInfoFg, fwz: () => context.appColors.info),
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    l10n.confirmSwitchOnlyPayDifference,
                    style: context.eventText.or(EventTextKind.bodySm, fwz: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                      color: context.eventColorOr((p) => p.statusInfoFg, fwz: () => context.appColors.info),
                    ))?.copyWith(color: context.eventColorOr((p) => p.statusInfoFg, fwz: () => context.appColors.info)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;

  const _Row({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: context.eventText.or(EventTextKind.bodyMd, fwz: theme.textTheme.bodyMedium?.copyWith(fontSize: 14.sp)),
        ),
        Text(
          value,
          style: context.eventText.or(EventTextKind.bodyMd, fwz: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
          )),
        ),
      ],
    );
  }
}

class _NoPaymentCard extends StatelessWidget {
  final AppLocalizations l10n;
  final bool isDark;
  const _NoPaymentCard({required this.l10n, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = context.eventColorOr((p) => p.statusSuccessFg, fwz: () => context.appColors.success).withValues(alpha: 0.14);
    final border = context.eventColorOr((p) => p.statusSuccessFg, fwz: () => context.appColors.success);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              color: context.eventColorOr((p) => p.statusSuccessFg, fwz: () => context.appColors.success).withValues(alpha: 0.16),
              borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 10),
            ),
            child: Center(
              child: PhosphorIcon(
                PhosphorIconsBold.checkCircle,
                size: 20.r,
                color: context.eventColorOr((p) => p.statusSuccessFg, fwz: () => context.appColors.success),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.confirmSwitchNoPaymentTitle,
                  style: context.eventText.or(EventTextKind.labelMd, fwz: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.sp,
                    color: context.eventColorOr((p) => p.statusSuccessFg, fwz: () => context.appColors.success),
                  ))?.copyWith(
                    color: context.appColors.isFwz
                        ? context.eventColorOr((p) => p.statusSuccessFg, fwz: () => context.appColors.success)
                        : context.eventColors.textPrimary,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  l10n.confirmSwitchNoPaymentBody,
                  style: context.eventText.or(EventTextKind.bodySm, fwz: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    color: context.eventColorOr((p) => p.statusSuccessFg, fwz: () => context.appColors.success),
                  ))?.copyWith(
                    color: context.appColors.isFwz
                        ? context.eventColorOr((p) => p.statusSuccessFg, fwz: () => context.appColors.success)
                        : context.eventColors.textSecondary,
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
