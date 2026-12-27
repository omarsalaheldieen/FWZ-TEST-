import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Cart upgrade payment summary: new price − owned ticket (red) − code
/// discount (green) = difference.
class CartSwitchPaymentSummary extends StatelessWidget {
  final String newPrice;
  final String difference;
  final String currency;
  final bool isFree;

  /// Owned ticket's credited value (red).
  final String ownedTicketPrice;

  /// The code's discount on the target (green).
  final String redeemCodeAmount;

  const CartSwitchPaymentSummary({
    super.key,
    required this.newPrice,
    required this.difference,
    required this.currency,
    required this.isFree,
    required this.ownedTicketPrice,
    required this.redeemCodeAmount,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;
    final border = p.borderDefault;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: context.eventColors.bgCanvas,
        borderRadius: context.eventRadii.xl,
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.confirmSwitchPaymentSummaryTitle,
            style: context.eventText.style(EventTextKind.badgeWide).copyWith(color: p.textTertiary),
          ),
          SizedBox(height: 14.h),
          _Row(label: l10n.confirmSwitchNewPrice, value: '$currency $newPrice'),
          SizedBox(height: 10.h),
          _Row(
            label: l10n.confirmSwitchOwnedTicketPriceLabel,
            value: '- $currency $ownedTicketPrice',
            valueColor: p.statusDangerFg,
          ),
          SizedBox(height: 10.h),
          _Row(
            label: l10n.confirmSwitchRedeemCodeLabel,
            value: '- $currency $redeemCodeAmount',
            valueColor: p.statusSuccessFg,
          ),
          SizedBox(height: 14.h),
          Divider(color: border, height: 1),
          SizedBox(height: 14.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: p.bgSurface,
              borderRadius: context.eventRadii.md,
              border: Border.all(color: border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.confirmSwitchDifferenceToPay,
                  style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: p.textSecondary),
                ),
                Text(
                  '$currency $difference',
                  style: context.eventText.style(EventTextKind.displaySm).copyWith(color: p.textAccent),
                ),
              ],
            ),
          ),
          if (isFree) ...[
            SizedBox(height: 14.h),
            _NoPaymentCard(l10n: l10n),
          ] else ...[
            SizedBox(height: 10.h),
            Row(
              children: [
                PhosphorIcon(
                  PhosphorIconsFill.info,
                  size: 14.r,
                  color: p.statusInfoFg,
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    l10n.confirmSwitchOnlyPayDifference,
                    style: context.eventText.style(EventTextKind.bodySm).copyWith(color: p.statusInfoFg),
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

  /// Optional [value] tint (null = default text colour).
  final Color? valueColor;

  const _Row({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: context.eventText.style(EventTextKind.bodyMd),
        ),
        Text(
          value,
          style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: valueColor),
        ),
      ],
    );
  }
}

class _NoPaymentCard extends StatelessWidget {
  final AppLocalizations l10n;
  const _NoPaymentCard({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final bg = p.statusSuccessBg;
    final border = p.statusSuccessBorder;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: context.eventRadii.xl,
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              color: p.statusSuccessFg.withValues(alpha: 0.15),
              borderRadius: context.eventRadii.md,
            ),
            child: Center(
              child: PhosphorIcon(
                PhosphorIconsBold.checkCircle,
                size: 20.r,
                color: p.statusSuccessFg,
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
                  style: context.eventText.style(EventTextKind.labelMd).copyWith(color: p.textPrimary),
                ),
                SizedBox(height: 2.h),
                Text(
                  l10n.confirmSwitchNoPaymentBody,
                  style: context.eventText.style(EventTextKind.bodySm).copyWith(color: p.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
