import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/core/utils/hex_color.dart';
import 'package:fwz/features/cart/model/cart_feature_flags.dart';
import 'package:fwz/features/cart/model/cart_model.dart';
import 'package:fwz/features/cart/view_model/cart_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

class CartItemCard extends StatelessWidget {
  final CartItemModel item;
  final CartViewModel vm;

  const CartItemCard({super.key, required this.item, required this.vm});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final theme = Theme.of(context);
    final isRemoving = vm.isRemoving(item.purchasableId);
    // Dim the + button only for items whose purchasableId is in _limitedIds
    final plusLimited = vm.isPlusLimited(item.purchasableId);
    // Unavailable: flagged after a checkout failure or by GET /cart.
    final isUnavailable = item.invalid;
    // No ticket data (the server omitted it): show placeholder text.
    final isPlaceholder = item.title.isEmpty;
    final l10n = AppLocalizations.of(context)!;
    final displayTitle = isPlaceholder
        ? l10n.cartUnavailableTicketTitle
        : item.title;
    // Per-ticket discount badge, real rows only
    final showDiscount = item.hasDiscount && !isPlaceholder;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: isRemoving ? 0.5 : 1.0,
      child: Container(
        padding: EdgeInsets.fromLTRB(12.w, 12.h, 14.w, 15.h),
        decoration: BoxDecoration(
          color: context.eventColors.bgCanvas,
          border: Border.all(
            color: isUnavailable
                ? context.eventColors.statusDangerFg
                : context.eventColors.borderDefault,
            width: 1,
          ),
          borderRadius: context.eventRadii.xl,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CoverImage(url: item.logoUrl),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left: title, then tier
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayTitle,
                              style: context.eventText
                                  .style(EventTextKind.labelLg)
                                  .copyWith(
                                    decoration: isUnavailable
                                        ? TextDecoration.lineThrough
                                        : null,
                                    decorationColor:
                                        context.eventColors.statusDangerFg,
                                    color: isUnavailable
                                        ? context.eventColors.textSecondary
                                        : null,
                                  ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (item.tierName.isNotEmpty && !isPlaceholder) ...[
                              SizedBox(height: 2.h),
                              Row(
                                children: [
                                  PhosphorIcon(
                                    PhosphorIconsFill.ticket,
                                    size: 14.r,
                                    color:
                                        parseHexColor(item.tierIconColor) ??
                                        p.textTertiary,
                                  ),
                                  SizedBox(width: 4.w),
                                  Expanded(
                                    child: Text(
                                      item.tierName.toUpperCase(),
                                      style: context.eventText
                                          .style(EventTextKind.bodySm)
                                          .copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSecondaryContainer,
                                          ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            if (showDiscount) ...[
                              SizedBox(height: 6.h),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: p.actionSecondaryFg,
                                  borderRadius: context.eventRadii.full,
                                ),
                                child: Text(
                                  l10n.cartDiscountBadge(
                                    formatCartPercent(item.discountPercentage!),
                                  ),
                                  style: context.eventText
                                      .style(EventTextKind.badge)
                                      .copyWith(color: p.textOnSecondary),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                      // Right: price (+ struck-through), then the quantity slot
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (!isPlaceholder) ...[
                            Text(
                              vm.formatPrice(
                                item.totalFinalPrice,
                                vm.currency,
                                // 0 shows as "Free"
                                freeLabel: l10n.priceFree,
                              ),
                              style: context.eventText.style(
                                EventTextKind.labelMd,
                              ),
                            ),
                            if (item.showPriceComparison) ...[
                              SizedBox(height: 2.h),
                              Text(
                                vm.formatPrice(
                                  item.originalTotalPrice!,
                                  vm.currency,
                                ),
                                style: context.eventText
                                    .style(EventTextKind.bodySm)
                                    .copyWith(
                                      color: context.eventColors.textSecondary,
                                      decoration: TextDecoration.lineThrough,
                                      decorationColor:
                                          context.eventColors.textSecondary,
                                    ),
                              ),
                            ],
                            SizedBox(height: 6.h),
                          ],
                          _QuantitySlot(
                            item: item,
                            isRemoving: isRemoving,
                            isAdding: vm.isAdding(item.purchasableId),
                            plusLimited: plusLimited,
                            isUnavailable: isUnavailable,
                            l10n: l10n,
                            onRemoveOne: () => vm.removeItem(item),
                            onAddOne: () => vm.addItem(item, context),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (isUnavailable) ...[
                    SizedBox(height: 4.h),
                    Text(
                      AppErrorMapper.mapCartItemUnavailable(
                        item.invalidReason,
                        context,
                      ),
                      style: context.eventText
                          .style(EventTextKind.bodySm)
                          .copyWith(color: context.eventColors.statusDangerFg),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Cover image
class _CoverImage extends StatelessWidget {
  final String? url;
  const _CoverImage({this.url});

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: context.eventColors.borderDefault.withValues(alpha: 0.3),
      child: Center(
        child: PhosphorIcon(
          PhosphorIconsRegular.ticket,
          size: 22.r,
          color: context.eventColors.textSecondary,
        ),
      ),
    );

    return AppNetworkImage(
      imageUrl: url,
      width: 50.r,
      height: 50.r,
      borderRadius: context.eventRadii.lg,
      errorWidget: placeholder,
    );
  }
}

/// Stepper or single Remove pill, per CartFeatureFlags.
class _QuantitySlot extends StatelessWidget {
  final CartItemModel item;
  final bool isRemoving;
  final bool isAdding;
  final bool plusLimited;
  final bool isUnavailable;
  final AppLocalizations l10n;
  final VoidCallback onRemoveOne;
  final VoidCallback onAddOne;

  const _QuantitySlot({
    required this.item,
    required this.isRemoving,
    required this.isAdding,
    required this.plusLimited,
    required this.isUnavailable,
    required this.l10n,
    required this.onRemoveOne,
    required this.onAddOne,
  });

  @override
  Widget build(BuildContext context) {
    if (CartFeatureFlags.singleUnitCartItemsEnabled) {
      return _RemoveButton(
        isRemoving: isRemoving,
        l10n: l10n,
        onTap: onRemoveOne,
      );
    }
    return _QuantityStepper(
      quantity: item.quantity,
      isRemoving: isRemoving,
      isAdding: isAdding,
      plusLimited: plusLimited,
      isUnavailable: isUnavailable,
      onRemoveOne: onRemoveOne,
      onAddOne: onAddOne,
    );
  }
}

/// Single "Remove" pill (single-unit items); same compact danger style as the
/// ticket card's Remove state.
class _RemoveButton extends StatelessWidget {
  final bool isRemoving;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  const _RemoveButton({
    required this.isRemoving,
    required this.l10n,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    // Destructive pill: the event's danger state colours
    final dangerFg = p.statusDangerFg;
    final dangerBg = p.statusDangerBg;

    return SizedBox(
      width: 90.w,
      height: 32.h,
      child: CustomButton(
        text: l10n.cartRedemptionRemoveButton,
        onPressed: onTap,
        isLoading: isRemoving,
        height: 32,
        padding: EdgeInsets.zero,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        buttonColor: dangerBg,
        textColor: dangerFg,
        loaderColor: dangerFg,
        borderColor: dangerFg,
        loaderSize: 20,
      ),
    );
  }
}

// Quantity stepper
class _QuantityStepper extends StatelessWidget {
  final int quantity;
  final bool isRemoving;
  final bool isAdding;

  /// True only for THIS item when it (or a later tap) hit the limit
  final bool plusLimited;

  /// Unavailable item: "+" stays disabled; only "−"/delete works.
  final bool isUnavailable;
  final VoidCallback onRemoveOne;
  final VoidCallback onAddOne;

  const _QuantityStepper({
    required this.quantity,
    required this.isRemoving,
    required this.isAdding,
    required this.plusLimited,
    required this.isUnavailable,
    required this.onRemoveOne,
    required this.onAddOne,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    // "+" is dimmed/disabled when limited by the cart cap OR when this item
    // is no longer available for purchase.
    final plusDimmed = plusLimited || isUnavailable;

    return Container(
      height: 32.h,
      width: 90.w,
      decoration: BoxDecoration(
        border: Border.all(
          color: context.eventColors.borderDefault,
          width: 0.5,
        ),
        borderRadius: context.eventRadii.md,
      ),
      child: Row(
        children: [
          // Minus / trash button — never dimmed by limit or availability;
          // user can always decrease quantity or remove the item.
          _StepperButton(
            onTap: (isRemoving || isAdding) ? null : onRemoveOne,
            isLoading: isRemoving,
            loadingColor: context.eventColors.statusDangerFg,
            bgColor: quantity <= 1
                ? p.statusDangerBg
                : context.eventColors.statusSuccessBg,
            icon: quantity <= 1
                ? PhosphorIconsFill.trash
                : PhosphorIconsBold.minus,
            iconColor: quantity <= 1
                ? context.eventColors.statusDangerFg
                : context.eventColors.actionPrimaryBg,
            iconSize: quantity <= 1 ? 12.r : 13.r,
            isDimmed: false,
          ),
          Expanded(
            child: Center(
              child: Text(
                quantity.toString(),
                style: context.eventText.style(EventTextKind.bodyMd),
              ),
            ),
          ),
          // Plus button — dimmed when THIS item is in _limitedIds, or when
          // it's no longer available for purchase (isUnavailable).
          _StepperButton(
            onTap: (isAdding || isRemoving || plusDimmed) ? null : onAddOne,
            isLoading: isAdding,
            loadingColor: context.eventColors.actionPrimaryBg,
            bgColor: context.eventColors.statusSuccessBg,
            icon: PhosphorIconsBold.plus,
            iconColor: plusDimmed
                ? context.eventColors.textSecondary.withValues(alpha: 0.35)
                : context.eventColors.actionPrimaryBg,
            iconSize: 13.r,
            isDimmed: plusDimmed,
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final VoidCallback? onTap;
  final bool isLoading;
  final Color loadingColor;
  final Color bgColor;
  final IconData icon;
  final Color iconColor;
  final double iconSize;
  final bool isDimmed;

  const _StepperButton({
    required this.onTap,
    required this.isLoading,
    required this.loadingColor,
    required this.bgColor,
    required this.icon,
    required this.iconColor,
    required this.iconSize,
    required this.isDimmed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(4.r),
        child: Opacity(
          opacity: isDimmed ? 0.35 : 1.0,
          child: Container(
            width: 24.r,
            height: 24.r,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: context.eventRadii.sm,
            ),
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: 10.r,
                      height: 10.r,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.5,
                        valueColor: AlwaysStoppedAnimation<Color>(loadingColor),
                      ),
                    )
                  : PhosphorIcon(icon, size: iconSize, color: iconColor),
            ),
          ),
        ),
      ),
    );
  }
}
