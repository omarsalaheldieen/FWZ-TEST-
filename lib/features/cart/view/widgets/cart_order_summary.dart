import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/inputs/pay_with_valu_button.dart';
import 'package:fwz/core/app/providers/cart_provider.dart';
import 'package:fwz/core/config/payment_feature_flags.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/analytics/meta_events_service.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/cart/view/widgets/cart_complete_profile_sheet.dart';
import 'package:fwz/features/cart/view_model/cart_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Order summary with the breakdown lines and checkout buttons. Free orders
/// skip the profile gate; Valu only changes the POST /checkout body.
class CartOrderSummary extends StatefulWidget {
  final CartViewModel vm;
  const CartOrderSummary({super.key, required this.vm});

  @override
  State<CartOrderSummary> createState() => _CartOrderSummaryState();
}

class _CartOrderSummaryState extends State<CartOrderSummary> {
  // Which button started the request (only it shows the spinner).
  bool _isValuLoading = false;

  // [payWithValu] only changes the POST /checkout body (CARD_ONLY).
  Future<void> _onCheckout({bool payWithValu = false}) async {
    if (payWithValu && mounted) setState(() => _isValuLoading = true);
    try {
      await _runCheckout(payWithValu: payWithValu);
    } finally {
      if (payWithValu && mounted) setState(() => _isValuLoading = false);
    }
  }

  Future<void> _runCheckout({bool payWithValu = false}) async {
    // Free orders (total already 0) skip the profile gate.
    final isFreeOrder = widget.vm.cart.totalValue <= 0.001;
    if (!isFreeOrder) {
      // Profile gate: first/last name required (re-checked via GET /me).
      final isProfileComplete = await widget.vm.ensureProfileComplete();
      if (!mounted) return;

      if (!isProfileComplete) {
        MetaEventsService.logCheckoutProfileGate();
        await CartCompleteProfileSheet.show(context);
        return;
      }
    }

    widget.vm.logCheckoutStarted();

    final response = await widget.vm.initiateCheckout(payWithValu: payWithValu);

    if (!mounted) return;

    if (response == null) {
      // Network error — button already reset by VM. User can tap again.
      return;
    }

    if (response.isFreeOrder) {
      // Backend fulfilled the order for free — no payment needed.
      // Clear cart and go directly to My Tickets.
      CartProvider.instance.clear();
      AnalyticsService.logPaymentSuccess(
        amount: 0,
        currency: response.currency.isNotEmpty ? response.currency : 'EGP',
      );
      context.go(AppRoutes.myTickets);
      return;
    }

    // Paid: open the checkout page with this response (no second POST).
    context.push(AppRoutes.paymentCheckout, extra: response);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final vm = widget.vm;
    final count = vm.cart.itemCount;
    final subtotalStr = vm.formatPrice(
      vm.subtotal,
      vm.currency,
      // 0 shows as "Free"
      freeLabel: l10n.priceFree,
    );
    final totalStr = vm.formatPrice(
      vm.total,
      vm.currency,
      freeLabel: l10n.priceFree,
    );
    // A real minus sign (−, U+2212), not a hyphen
    final hasTicketDiscount = vm.hasTicketDiscount;
    final ticketDiscountStr = hasTicketDiscount
        ? '− ${vm.formatPrice(vm.ticketDiscountTotal, vm.currency)}'
        : null;
    final hasCartWideDiscount = vm.hasCartDiscount;
    final cartWideDiscountStr = hasCartWideDiscount
        ? '− ${vm.formatPrice(vm.cartWideDiscountTotal, vm.currency)}'
        : null;
    final hasRedemptionDiscount = vm.hasRedemptionDiscount;
    final redemptionDiscountStr = hasRedemptionDiscount
        ? '− ${vm.formatPrice(vm.redemptionCodeDiscountTotal, vm.currency)}'
        : null;
    // Owned-ticket credit toward a code upgrade (shown in the danger colour).
    final hasOwnedUpgrade = vm.cart.hasOwnedUpgrade;
    final ownedUpgradeStr = hasOwnedUpgrade
        ? '− ${vm.formatPrice(vm.cart.displayOwnedUpgradeTotal, vm.currency)}'
        : null;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: context.eventColors.bgCanvas,
        border: Border.all(color: context.eventColors.borderDefault, width: 1),
        borderRadius: context.eventRadii.xl,
      ),
      child: Column(
        children: [
          // Summary card
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: context.eventColors.bgCanvas,
              border: Border.all(color: context.eventColors.borderDefault, width: 1),
              borderRadius: context.eventRadii.md,
            ),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l10n.cartOrderSummaryTitle,
                    style: context.eventText.style(EventTextKind.titleMd).copyWith(color: context.eventColors.textPrimary),
                  ),
                ),
                SizedBox(height: 10.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.cartSubtotalLabel(count),
                      style: context.eventText.style(EventTextKind.bodyMd),
                    ),
                    Text(
                      subtotalStr,
                      style: context.eventText.style(EventTextKind.labelLg),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Divider(
                  color: context.eventColors.borderDefault,
                  thickness: 1,
                  height: 1,
                ),
                // Ticket and cart-wide (tiered) discounts: separate pills,
                // each shown only when non-zero
                if (hasTicketDiscount) ...[
                  SizedBox(height: 10.h),
                  _SummaryLine(
                    label: l10n.cartTicketDiscountLabel,
                    value: ticketDiscountStr!,
                    valueColor: p.statusInfoFg,
                    pillBg: p.statusInfoBg,
                  ),
                ],
                if (hasCartWideDiscount) ...[
                  SizedBox(height: 10.h),
                  _SummaryLine(
                    label: l10n.cartDiscountLabel,
                    value: cartWideDiscountStr!,
                    valueColor: p.statusInfoFg,
                    pillBg: p.statusInfoBg,
                  ),
                ],
                // Code discount (green text)
                if (hasRedemptionDiscount) ...[
                  SizedBox(height: 10.h),
                  _SummaryLine(
                    label: l10n.cartRedemptionCodeDiscountLabel,
                    value: redemptionDiscountStr!,
                    valueColor: p.statusSuccessFg,
                  ),
                ],
                // Owned-ticket credit: plain row in the danger colour
                if (hasOwnedUpgrade) ...[
                  SizedBox(height: 10.h),
                  _SummaryLine(
                    label: l10n.cartOwnedTicketLabel,
                    value: ownedUpgradeStr!,
                    valueColor: p.statusDangerFg,
                    padded: false,
                  ),
                ],
                SizedBox(height: 10.h),
                Container(
                  height: 64.h,
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: context.eventColors.borderDefault,
                      width: 1,
                    ),
                    borderRadius: context.eventRadii.lg,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.cartTotalAmount,
                        style: context.eventText.style(EventTextKind.titleMd),
                      ),
                      Text(
                        totalStr,
                        style: context.eventText.style(EventTextKind.displaySm).copyWith(color: context.eventColors.textAccent),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),

          // Checkout button; disabled while an item is unavailable
          CustomButton(
            text: l10n.cartProceedToCheckout,
            isLoading: vm.isCheckoutLoading && !_isValuLoading,
            isEnabled: !vm.hasUnavailableItems && !_isValuLoading,
            onPressed: _onCheckout,
          ),

          SizedBox(height: 8.h),

          // Pay with Valu (same flow, paymentMode CARD_ONLY); hidden with
          // its gap when PaymentFeatureFlags.valuEnabled is off
          if (PaymentFeatureFlags.valuEnabled) ...[
            PayWithValuButton(
              isLoading: _isValuLoading,
              isDisabled:
                  (vm.isCheckoutLoading && !_isValuLoading) ||
                  vm.hasUnavailableItems,
              onPressed: () => _onCheckout(payWithValu: true),
            ),
            SizedBox(height: 8.h),
          ],

          // Continue shopping
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: OutlinedButton(
              onPressed: (vm.isCheckoutLoading || _isValuLoading)
                  ? null
                  : () => context.pop(),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: context.eventColors.borderFocus,
                  width: 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: context.eventRadii.md,
                ),
              ),
              child: Text(
                l10n.cartContinueShopping,
                style: context.eventText.style(EventTextKind.buttonLg),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One summary line: label on the left, bold [value] on the right, in a
/// tinted pill when [pillBg] is set.
class _SummaryLine extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final Color? pillBg;
  final bool padded;

  const _SummaryLine({
    required this.label,
    required this.value,
    required this.valueColor,
    this.pillBg,
    this.padded = true,
  });

  @override
  Widget build(BuildContext context) {
    final text = Text(
      value,
      style: context.eventText.style(EventTextKind.labelLg).copyWith(color: valueColor),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: context.eventText.style(EventTextKind.bodyMd)),
        if (padded)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            decoration: BoxDecoration(
              color: pillBg,
              borderRadius: context.eventRadii.full,
            ),
            child: text,
          )
        else
          text,
      ],
    );
  }
}
