import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/core/utils/hex_color.dart';
import 'package:fwz/features/cart/model/cart_model.dart';
import 'package:fwz/features/cart/view_model/cart_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:shimmer/shimmer.dart';

/// Card in the "N REDEEMED" section (one per redeemed slot), green-bordered.
class CartRedeemedTicketCard extends StatelessWidget {
  final CartRedeemedItemModel item;
  final CartViewModel vm;

  const CartRedeemedTicketCard({
    super.key,
    required this.item,
    required this.vm,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;
    final rc = item.redemptionCode;

    // Secondary background, green border
    final cardBg = p.bgSurface;
    final borderColor = p.statusSuccessFg;

    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 12.h, 14.w, 15.h),
      decoration: BoxDecoration(
        color: cardBg,
        border: Border.all(color: borderColor, width: 1),
        borderRadius: context.eventRadii.xl,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _RedeemedCoverImage(url: item.logoUrl),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Row 1: title | final (discounted) price
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: context.eventText.style(EventTextKind.labelLg),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    // Final price (post-code) — bold, same size as normal card
                    Text(
                      vm.formatPrice(
                        item.finalPrice,
                        vm.currency,
                        // 0 shows as "Free"
                        freeLabel: l10n.priceFree,
                      ),
                      style: context.eventText.style(EventTextKind.labelMd),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),

                // "Upgraded from X (type)" when this replaced an owned ticket
                if (item.ownedUpgrade != null) ...[
                  Row(
                    children: [
                      PhosphorIcon(
                        PhosphorIconsBold.arrowFatLineUp,
                        size: 12.r,
                        color: borderColor,
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Text(
                          l10n.cartUpgradeFromLabel(
                            item.ownedUpgrade!.sourceTicketTitle,
                            item.ownedUpgrade!.sourceTicketType,
                          ),
                          style: context.eventText.style(EventTextKind.metaMedium).copyWith(color: borderColor),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                ],

                // Row 2: tier icon + name | original price (grey, small)
                Row(
                  children: [
                    if (item.tierName.isNotEmpty) ...[
                      PhosphorIcon(
                        PhosphorIconsFill.ticket,
                        size: 16.r,
                        color: parseHexColor(item.tierIconColor) ?? p.textTertiary,
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Text(
                          item.tierName.toUpperCase(),
                          style: context.eventText.style(EventTextKind.bodySm).copyWith(color: context.eventColors.textSecondary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ] else
                      const Spacer(),
                    // Original price without the code (grey, small)
                    Text(
                      vm.formatPrice(
                        item.effectivePrice,
                        vm.currency,
                        freeLabel: l10n.priceFree,
                      ),
                      style: context.eventText.style(EventTextKind.bodySm).copyWith(color: context.eventColors.textSecondary, decoration: TextDecoration.lineThrough, decorationColor: context.eventColors.textSecondary),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),

                // Row 3: code pill | "Remove code" button
                Row(
                  children: [
                    // Code pill: "CODE · -X%"
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: context.eventColors.bgCanvas,
                        border: Border.all(color: p.statusSuccessFg, width: 1),
                        borderRadius: context.eventRadii.full,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PhosphorIcon(
                            PhosphorIconsFill.tag,
                            size: 12.r,
                            color: p.statusSuccessFg,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            '${rc.code} · -${formatCartPercent(rc.discountPercentage)}%',
                            style: context.eventText.style(EventTextKind.metaMedium).copyWith(color: p.textPrimary),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    // "Remove code" — tappable grey text
                    GestureDetector(
                      onTap: vm.isRemoveCodeLoading
                          ? null
                          : () => vm.removeRedemptionCode(
                              item.redemptionCode.code,
                            ),
                      child: vm.isRemoveCodeLoading
                          ? SizedBox(
                              width: 12.r,
                              height: 12.r,
                              child: CircularProgressIndicator(
                                strokeWidth: 1.5,
                                color: context.eventColors.textSecondary,
                              ),
                            )
                          : Text(
                              l10n.cartRedemptionRemoveCode,
                              style: context.eventText.style(EventTextKind.labelMd).copyWith(color: context.eventColors.statusDangerFg),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Cover image (same as CartItemCard._CoverImage)
class _RedeemedCoverImage extends StatelessWidget {
  final String? url;
  const _RedeemedCoverImage({this.url});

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

    return ClipRRect(
      borderRadius: context.eventRadii.lg,
      child: SizedBox(
        width: 50.r,
        height: 50.r,
        child: url != null
            ? CachedNetworkImage(
                key: ValueKey(url),
                imageUrl: url!,
                fit: BoxFit.cover,
                placeholder: (_, _) => Shimmer.fromColors(
                  baseColor: context.eventColors.shimmerBase,
                  highlightColor: context.eventColors.shimmerHighlight,
                  child: Container(color: context.eventColors.shimmerBase),
                ),
                errorWidget: (_, _, _) => placeholder,
              )
            : placeholder,
      ),
    );
  }
}
