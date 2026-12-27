import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/payment/model/payment_model.dart';
import 'package:fwz/features/payment/model/payment_result_args.dart';
import 'package:fwz/features/payment/view_model/payment_sdk_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Payment failed. "Try Again" calls retry-payment, relaunches the SDK and
/// replaces this page with a new result (verified with the new merchant ref).
class PaymentFailContent extends StatefulWidget {
  final PaymentReceiptModel? receipt;
  final String orderId;

  const PaymentFailContent({super.key, this.receipt, required this.orderId});

  @override
  State<PaymentFailContent> createState() => _PaymentFailContentState();
}

class _PaymentFailContentState extends State<PaymentFailContent> {
  bool _isRetrying = false;
  String? _retryError;

  Future<void> _onTryAgain() async {
    if (_isRetrying) return;

    setState(() {
      _isRetrying = true;
      _retryError = null;
    });

    try {
      // The VM fetches fresh credentials, launches the SDK and returns args
      // with the new orderMerchantRef.
      final sdkVm = PaymentSdkViewModel();
      final PaymentResultArgs? result = await sdkVm.launchFromRetry(
        widget.orderId,
      );

      if (!mounted) return;

      if (result != null) {
        // Replace, so no stale fail page stays in the back stack
        context.pushReplacement(AppRoutes.paymentResult, extra: result);
      }
      // null: retry/SDK error or dismissal (sdkVm's error isn't shown here).
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _retryError = AppLocalizations.of(context)!.errorGeneral;
      });
    } finally {
      if (mounted) setState(() => _isRetrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final error = context.eventColorOr((p) => p.statusDangerFg, fwz: () => theme.colorScheme.error);

    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 0.h, 24.w, 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgPicture.asset(
            'assets/images/Icons/fail.svg',
            width: 90.r,
            height: 90.r,
            colorFilter: ColorFilter.mode(error, BlendMode.srcIn),
          ),
          SizedBox(height: 12.h),
          Text(
            l10n.paymentFailTitle,
            style: context.eventText.style(EventTextKind.displayMd),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10.h),
          Text(
            l10n.paymentFailSubtitle,
            style: context.eventText.style(EventTextKind.bodyLg).copyWith(color: context.eventColorOr((p) => p.textSecondary, fwz: () => theme.colorScheme.onSecondaryContainer)),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 32.h),

          // Error banner
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: error.withValues(alpha: 0.08),
              borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
              border: Border.all(color: error),
            ),
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: error.withValues(alpha: 0.15),
                    borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 12),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(12.r),
                    child: PhosphorIcon(
                      PhosphorIconsBold.xCircle,
                      size: 20.r,
                      color: error,
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.paymentFailErrorTitle,
                        style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: error),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        l10n.paymentFailErrorSubtitle,
                        style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: error),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (_retryError != null) ...[
            SizedBox(height: 12.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                color: error.withValues(alpha: 0.06),
                borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 8),
              ),
              child: Text(
                _retryError!,
                style: context.eventText.style(EventTextKind.bodySm).copyWith(color: error),
                textAlign: TextAlign.center,
              ),
            ),
          ],

          SizedBox(height: 32.h),

          CustomButton(
            text: l10n.paymentTryAgain,
            isLoading: _isRetrying,
            onPressed: _isRetrying ? null : _onTryAgain,
          ),
          SizedBox(height: 12.h),

          SizedBox(
            width: double.infinity,
            height: 52.h,
            child: OutlinedButton(
              onPressed: _isRetrying ? null : () => context.go('/tickets'),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: context.eventColorOr((p) => p.borderFocus, fwz: () => Theme.of(context).colorScheme.primary),
                  width: 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 12),
                ),
              ),
              child: Text(
                l10n.paymentBackToTickets,
                style: context.eventText.style(EventTextKind.buttonLg).copyWith(color: context.eventColorOr((p) => p.textPrimary, fwz: () => theme.colorScheme.onPrimary)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
