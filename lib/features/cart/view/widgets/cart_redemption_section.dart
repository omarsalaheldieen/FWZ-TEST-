import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/cart/view/widgets/cart_redemption_cannot_replace_sheet.dart';
import 'package:fwz/features/cart/view/widgets/cart_redemption_confirm_sheet.dart';
import 'package:fwz/features/cart/view_model/cart_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Redemption code input. A CONFIRM_* reply opens the confirm sheet; the
/// "cannot replace" 422 opens its own sheet.
class CartRedemptionSection extends StatefulWidget {
  final CartViewModel vm;

  const CartRedemptionSection({super.key, required this.vm});

  @override
  State<CartRedemptionSection> createState() => _CartRedemptionSectionState();
}

class _CartRedemptionSectionState extends State<CartRedemptionSection> {
  late final TextEditingController _controller;

  CartViewModel get vm => widget.vm;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: vm.redemptionCode);
  }

  @override
  void didUpdateWidget(covariant CartRedemptionSection old) {
    super.didUpdateWidget(old);
    // After a successful apply the VM clears _redemptionCode — sync the
    // controller so the field also empties without a setState.
    if (vm.redemptionCode.isEmpty && _controller.text.isNotEmpty) {
      _controller.clear();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleRedeem() async {
    await vm.applyRedemptionCode(context);

    // "Cannot replace" 422: show its sheet (exclusive with pendingConfirm).
    if (!mounted) return;
    final cannotReplace = vm.cannotReplaceInfo;
    if (cannotReplace != null) {
      vm.clearCannotReplaceInfo();
      await CartRedemptionCannotReplaceSheet.show(
        context,
        info: cannotReplace,
        currency: vm.currency,
      );
      return;
    }

    // CONFIRM_* reply: let the user confirm (POST /cart/codes/confirm).
    if (!mounted) return;
    final pending = vm.pendingConfirm;
    if (pending != null) {
      await CartRedemptionConfirmSheet.show(context, info: pending, vm: vm);
      // Dismissed or confirmed: clear any stale pending state.
      vm.clearPendingConfirm();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        border: Border.all(color: context.eventColors.borderDefault, width: 1),
        borderRadius: context.eventRadii.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.cartRedemptionCodeLabel,
                      style: context.eventText.style(EventTextKind.labelMd),
                    ),
                    SizedBox(height: 4.h),
                    Container(
                      height: 48.h,
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      decoration: BoxDecoration(
                        color: context.eventColors.bgCanvas,
                        border: Border.all(
                          color: vm.redeemError != null
                              ? context.eventColors.statusDangerFg
                              : context.eventColors.borderDefault,
                          width: 1,
                        ),
                        borderRadius: context.eventRadii.lg,
                      ),
                      child: Row(
                        children: [
                          PhosphorIcon(
                            PhosphorIconsRegular.password,
                            size: 20.r,
                            color: context.eventColors.textTertiary,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              onChanged: vm.onRedemptionCodeChanged,
                              style: context.eventText.style(EventTextKind.bodyMd),
                              textCapitalization: TextCapitalization.characters,
                              decoration: InputDecoration(
                                hintText: l10n.cartRedemptionHint,
                                hintStyle: context.eventText.style(EventTextKind.bodyMd).copyWith(color: context.eventColors.textTertiary),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              SizedBox(
                width: 100.w,
                child: CustomButton(
                  text: l10n.cartRedeemButton,
                  isLoading: vm.isRedeemLoading,
                  isEnabled: !vm.isRedeemLoading,
                  onPressed: _handleRedeem,
                ),
              ),
            ],
          ),
          if (vm.redeemError != null) ...[
            SizedBox(height: 6.h),
            Text(
              vm.redeemError!,
              style: context.eventText.style(EventTextKind.bodySm).copyWith(color: context.eventColors.statusDangerFg),
            ),
          ] else ...[
            SizedBox(height: 8.h),
            Text(
              l10n.cartRedemptionDisclaimer,
              style: context.eventText.style(EventTextKind.bodySm).copyWith(color: context.eventColors.textTertiary),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
