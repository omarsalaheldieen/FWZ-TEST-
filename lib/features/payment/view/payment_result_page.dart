import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/event_location.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/payment/model/payment_result_args.dart';
import 'package:fwz/features/payment/view/widgets/payment_fail_content.dart';
import 'package:fwz/features/payment/view/widgets/payment_paid_unconfirmed_content.dart';
import 'package:fwz/features/payment/view/widgets/payment_success_content.dart';
import 'package:fwz/features/payment/view_model/payment_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

export 'package:fwz/features/payment/model/payment_result_args.dart';

/// Payment outcome page: verifies the order, then shows success, paid but
/// unconfirmed, fail or a verify error. Stateful to own the VM.
class PaymentResultPage extends StatefulWidget {
  final PaymentResultArgs args;
  const PaymentResultPage({super.key, required this.args});

  @override
  State<PaymentResultPage> createState() => _PaymentResultPageState();
}

class _PaymentResultPageState extends State<PaymentResultPage> {
  late final PaymentViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = PaymentViewModel(
      orderMerchantRef: widget.args.orderMerchantRef,
      deepLinkIsSuccess: widget.args.deepLinkIsSuccess,
      shouldVerify: widget.args.shouldVerify,
      orderId: widget.args.orderId,
    );
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _vm,
      child: const _PaymentResultView(),
    );
  }
}

/// Back button plus the content for the current verify state.
class _PaymentResultView extends StatelessWidget {
  const _PaymentResultView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PaymentViewModel>();
    final theme = Theme.of(context);

    // The paid-but-unconfirmed outcome is always dark (the event's media
    // palette), so the whole screen takes its background (no light-mode gap).
    return Scaffold(
      backgroundColor: vm.isPaidButOrderNotConfirmed
          ? context.eventMediaColors.bgSurfaceSunken
          : null,
      body: AppSafeArea(
        child: Column(
          children: [
            // Back button: always go() Home; popping would reveal the cart.
            Padding(
              padding: EdgeInsets.only(left: 8.w, top: 8.h),
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: vm.isLoading
                      ? null
                      : () => context.go(currentEventLocation()),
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
                        color: vm.isLoading
                            ? context.eventColorOr(
                                (p) => p.borderDefault,
                                fwz: () => theme.colorScheme.outline,
                              )
                            : context.eventColorOr(
                                (p) => p.textSecondary,
                                fwz: () =>
                                    theme.colorScheme.onSecondaryContainer,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Content
            Expanded(child: _buildContent(context, vm)),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, PaymentViewModel vm) {
    // Shimmer while verify-payment is in flight
    if (vm.isLoading) {
      return const _PaymentResultShimmer();
    }

    // Verify returned success
    if (vm.isSuccess) {
      return PaymentSuccessContent(receipt: vm.receipt!);
    }

    // Charged but the order didn't confirm: its own outcome, checked before
    // isFail so it never shows the "no charge, try again" screen.
    if (vm.isPaidButOrderNotConfirmed) {
      return const PaymentPaidUnconfirmedContent();
    }

    // Fail: the SDK reported failure or verify wasn't a success; orderId
    // lets the fail screen retry via the API.
    if (vm.isFail) {
      return PaymentFailContent(receipt: vm.receipt, orderId: vm.orderId);
    }

    // Verify network error or timeout: show retry
    return _VerifyErrorContent(vm: vm);
  }
}

/// Verify error with Retry and Go to Home.
class _VerifyErrorContent extends StatelessWidget {
  final PaymentViewModel vm;

  const _VerifyErrorContent({required this.vm});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final theme = Theme.of(context);
    final subText = p.textSecondary;

    return Padding(
      padding: EdgeInsets.all(24.r),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          PhosphorIcon(
            PhosphorIconsBold.wifiSlash,
            size: 56.r,
            color: context.eventColorOr(
              (p) => p.statusDangerFg,
              fwz: () => theme.colorScheme.error,
            ),
          ),
          SizedBox(height: 20.h),
          Text(
            AppLocalizations.of(context)!.paymentVerifyFailedTitle,
            style: context.eventText.style(EventTextKind.displayMd),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10.h),
          Text(
            AppLocalizations.of(context)!.paymentVerifyFailedBody,
            style: context.eventText
                .style(EventTextKind.bodyMd)
                .copyWith(color: subText),
            textAlign: TextAlign.center,
          ),
          if (vm.errorMessage != null) ...[
            SizedBox(height: 8.h),
            Text(
              vm.errorMessage!,
              style: context.eventText
                  .style(EventTextKind.bodySm)
                  .copyWith(color: subText),
              textAlign: TextAlign.center,
            ),
          ],
          SizedBox(height: 32.h),
          SizedBox(
            width: double.infinity,
            height: 52.h,
            child: ElevatedButton(
              onPressed: vm.retryVerify,
              style: ElevatedButton.styleFrom(
                backgroundColor: context.eventColorOr(
                  (p) => p.actionPrimaryBg,
                  fwz: () => Theme.of(context).colorScheme.primary,
                ),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: context.eventRadii.or(
                    EventRadiusToken.md,
                    fwz: 12,
                  ),
                ),
              ),
              child: Text(
                AppLocalizations.of(context)!.commonRetry,
                style: context.eventText
                    .style(EventTextKind.buttonLg)
                    .copyWith(
                      color: context.eventColorOr(
                        (p) => p.textOnPrimary,
                        fwz: () => theme.colorScheme.onSurface,
                      ),
                    ),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            height: 52.h,
            child: OutlinedButton(
              onPressed: () => context.go(currentEventLocation()),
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
                AppLocalizations.of(context)!.commonGoToHome,
                style: context.eventText.style(EventTextKind.buttonLg),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-page shimmer while verify runs.
class _PaymentResultShimmer extends StatelessWidget {
  const _PaymentResultShimmer();

  @override
  Widget build(BuildContext context) {
    final base = context.eventColorOr(
      (p) => p.shimmerBase,
      fwz: () => context.appColors.shimmerBase,
    );
    final highlight = context.eventColorOr(
      (p) => p.shimmerHighlight,
      fwz: () => context.appColors.shimmerHighlight,
    );
    final mask = context.eventColorOr(
      (p) => p.shimmerBase,
      fwz: () => Colors.white,
    );

    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 32.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 90.r,
              height: 90.r,
              decoration: BoxDecoration(
                color: mask,
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.full,
                  fwz: 999,
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Container(
              width: 220.w,
              height: 28.h,
              decoration: BoxDecoration(
                color: mask,
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.sm,
                  fwz: 6,
                ),
              ),
            ),
            SizedBox(height: 12.h),
            Container(
              width: 180.w,
              height: 16.h,
              decoration: BoxDecoration(
                color: mask,
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.sm,
                  fwz: 6,
                ),
              ),
            ),
            SizedBox(height: 28.h),
            Container(
              width: double.infinity,
              height: 340.h,
              decoration: BoxDecoration(
                color: mask,
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.xl,
                  fwz: 16,
                ),
              ),
            ),
            SizedBox(height: 24.h),
            Container(
              width: double.infinity,
              height: 52.h,
              decoration: BoxDecoration(
                color: mask,
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.md,
                  fwz: 14,
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Container(
              width: double.infinity,
              height: 72.h,
              decoration: BoxDecoration(
                color: mask,
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.md,
                  fwz: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
