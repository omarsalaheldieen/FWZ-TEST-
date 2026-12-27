import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/my_orders/model/order_card_model.dart';
import 'package:fwz/features/my_orders/view/widgets/order_status_badge.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Order list card: order number, item count and date, status, total. Same
/// tile style as the order lines on Order Details.
class OrderCard extends StatelessWidget {
  final OrderCardModel order;
  final VoidCallback onTap;

  const OrderCard({super.key, required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.appColors;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: context.eventColorOr((p) => p.bgSurfaceRaised, fwz: () => c.tile),
          borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 16),
          border: Border.all(color: context.eventColorOr((p) => p.borderSubtle, fwz: () => c.tileBorder)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '#${order.orderNumber}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.eventText.or(EventTextKind.labelLg, fwz: theme.textTheme.titleSmall?.copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                      color: context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink),
                    ))?.copyWith(color: context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink)),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '${order.itemCount} ${order.itemCount == 1 ? 'Item' : 'Items'}  ·  ${order.formattedDate}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.eventText.or(EventTextKind.metaMedium, fwz: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                      color: context.eventColorOr((p) => p.textSecondary, fwz: () => c.inkMuted),
                    ))?.copyWith(color: context.eventColorOr((p) => p.textSecondary, fwz: () => c.inkMuted)),
                  ),
                  SizedBox(height: 10.h),
                  OrderStatusBadge(status: order.status),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              order.formattedTotal,
              style: context.eventText.or(EventTextKind.labelLg, fwz: theme.textTheme.titleSmall?.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                height: 1.2,
                color: context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink),
              ))?.copyWith(color: context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink)),
            ),
            SizedBox(width: 8.w),
            PhosphorIcon(
              Directionality.of(context) == TextDirection.rtl
                  ? PhosphorIconsBold.caretLeft
                  : PhosphorIconsBold.caretRight,
              size: 16.r,
              color: context.eventColorOr((p) => p.textTertiary, fwz: () => c.hint),
            ),
          ],
        ),
      ),
    );
  }
}
