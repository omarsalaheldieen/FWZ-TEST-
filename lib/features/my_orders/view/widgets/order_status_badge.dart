import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/my_orders/model/order_status_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Order status pill (icon + label) tinted with the status tone.
class OrderStatusBadge extends StatelessWidget {
  final String status;

  const OrderStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final cfg = OrderStatusModel.badge(context, status);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: cfg.tone.withValues(alpha: 0.16),
        borderRadius: context.eventRadii.or(EventRadiusToken.full, fwz: 999),
        border: Border.all(color: cfg.tone.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(cfg.icon, size: 12.r, color: cfg.tone),
          SizedBox(width: 4.w),
          Text(
            cfg.label.toUpperCase(),
            style: context.eventText
                .or(
                  EventTextKind.badge,
                  fwz: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: cfg.tone,
                    fontWeight: FontWeight.w800,
                    fontSize: 10.sp,
                    letterSpacing: isRtl ? 0 : 1,
                    height: 1.2,
                  ),
                )
                ?.copyWith(color: cfg.tone),
          ),
        ],
      ),
    );
  }
}
