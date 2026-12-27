import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/checkout/checkout_model.dart';
import 'package:fwz/features/payment/view_model/payment_sdk_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Launches the Paymob SDK with the pre-fetched checkout, then replaces
/// itself with the result page.
class PaymentCheckoutPage extends StatefulWidget {
  /// From CartOrderSummary; holds the SDK credentials (no second checkout).
  final CheckoutResponse checkoutResponse;

  const PaymentCheckoutPage({super.key, required this.checkoutResponse});

  @override
  State<PaymentCheckoutPage> createState() => _PaymentCheckoutPageState();
}

class _PaymentCheckoutPageState extends State<PaymentCheckoutPage> {
  late final PaymentSdkViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = PaymentSdkViewModel();
    _vm.addListener(_onVmChanged);
    // Launch right after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) => _launch());
  }

  @override
  void dispose() {
    _vm.removeListener(_onVmChanged);
    _vm.dispose();
    super.dispose();
  }

  void _onVmChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _launch() async {
    // Pre-fetched, so the VM skips POST /checkout
    final outcome = await _vm.launchFromCart(
      preFetched: widget.checkoutResponse,
    );

    if (!mounted) return;

    switch (outcome) {
      case PaymentLaunchPaid(:final args):
        context.pushReplacement(AppRoutes.paymentResult, extra: args);

      case PaymentLaunchFree():
        // Safety net: CartOrderSummary handles free orders before this page
        context.go(AppRoutes.myTickets);

      case PaymentLaunchError():
      // The VM holds the error; build() shows it.
      case null:
      // isBusy guard: no-op.
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: !_vm.isBusy,
      child: Scaffold(
        backgroundColor: context.eventColorOr(
          (p) => p.bgCanvas,
          fwz: () => theme.scaffoldBackgroundColor,
        ),
        body: SafeArea(
          child: _vm.hasError
              ? _ErrorBody(vm: _vm, l10n: l10n, onRetry: _launch, theme: theme)
              : _LoadingBody(vm: _vm, l10n: l10n, theme: theme),
        ),
      ),
    );
  }
}

/// Branded "opening secure checkout" loading body.
class _LoadingBody extends StatelessWidget {
  final PaymentSdkViewModel vm;
  final AppLocalizations l10n;
  final ThemeData theme;

  const _LoadingBody({
    required this.vm,
    required this.l10n,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final primary = p.actionPrimaryBg;
    final subText = p.textSecondary;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72.r,
              height: 72.r,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.12),
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.full,
                  fwz: 999,
                ),
              ),
              child: Center(
                child: PhosphorIcon(
                  PhosphorIconsBold.lockKey,
                  size: 32.r,
                  color: primary,
                ),
              ),
            ),
            SizedBox(height: 24.h),
            SizedBox(
              width: 28.r,
              height: 28.r,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: primary,
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              l10n.paymentOpeningCheckout,
              style: context.eventText.style(EventTextKind.labelLg),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              l10n.paymentOpeningCheckoutSub,
              style: context.eventText
                  .style(EventTextKind.bodySm)
                  .copyWith(color: subText),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Error body with retry and back-to-cart buttons.
class _ErrorBody extends StatelessWidget {
  final PaymentSdkViewModel vm;
  final AppLocalizations l10n;
  final ThemeData theme;
  final VoidCallback onRetry;

  const _ErrorBody({
    required this.vm,
    required this.l10n,
    required this.theme,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final subText = p.textSecondary;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(top: 8.h),
              child: IconButton(
                onPressed: () => context.pop(),
                icon: Container(
                  width: 36.r,
                  height: 36.r,
                  decoration: BoxDecoration(
                    borderRadius: context.eventRadii.or(
                      EventRadiusToken.full,
                      fwz: 999,
                    ),
                    border: Border.all(
                      color: context.eventColorOr(
                        (p) => p.borderDefault,
                        fwz: () => theme.colorScheme.outline,
                      ),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: PhosphorIcon(
                      PhosphorIconsBold.arrowLeft,
                      size: 18.r,
                      color: context.eventColorOr(
                        (p) => p.textSecondary,
                        fwz: () => theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Spacer(),
          Container(
            width: 72.r,
            height: 72.r,
            decoration: BoxDecoration(
              color: context
                  .eventColorOr(
                    (p) => p.statusDangerFg,
                    fwz: () => theme.colorScheme.error,
                  )
                  .withValues(alpha: 0.1),
              borderRadius: context.eventRadii.or(
                EventRadiusToken.full,
                fwz: 999,
              ),
            ),
            child: Center(
              child: PhosphorIcon(
                PhosphorIconsBold.wifiSlash,
                size: 32.r,
                color: context.eventColorOr(
                  (p) => p.statusDangerFg,
                  fwz: () => theme.colorScheme.error,
                ),
              ),
            ),
          ),
          SizedBox(height: 20.h),
          Text(
            l10n.paymentSessionError,
            style: context.eventText.style(EventTextKind.labelLg),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          if (vm.errorMessage != null)
            Text(
              vm.errorMessage!,
              style: context.eventText
                  .style(EventTextKind.bodySm)
                  .copyWith(color: subText),
              textAlign: TextAlign.center,
            ),
          const Spacer(),
          CustomButton(text: l10n.paymentTryAgain, onPressed: onRetry),
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: OutlinedButton(
              onPressed: () => context.pop(),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: context.eventColorOr(
                    (p) => p.borderFocus,
                    fwz: () => Theme.of(context).colorScheme.primary,
                  ),
                  width: 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: context.eventRadii.or(
                    EventRadiusToken.md,
                    fwz: 12,
                  ),
                ),
              ),
              child: Text(
                l10n.paymentBackToCart,
                style: context.eventText.style(EventTextKind.buttonLg),
              ),
            ),
          ),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }
}
