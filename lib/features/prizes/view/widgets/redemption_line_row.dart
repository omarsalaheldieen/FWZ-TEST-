import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/prizes/view/widgets/prize_quantity_stepper.dart';
import 'package:fwz/features/prizes/view/widgets/prizes_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Prize row (thumbnail, title, points) for the request and confirmed
/// screens; only the [trailing] control differs.
class RedemptionLineRow extends StatelessWidget {
  final String title;
  final String? image;
  final int unitPoints;
  final int quantity;

  /// A [SelectionRowControl] or [ReservationRowControl].
  final Widget trailing;

  /// Can't be redeemed as is: red border, as on the grid card.
  final bool isInvalid;

  const RedemptionLineRow({
    super.key,
    required this.title,
    this.image,
    required this.unitPoints,
    required this.quantity,
    required this.trailing,
    this.isInvalid = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;

    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: p.bgSurface,
        borderRadius: context.eventRadii.xl,
        border: isInvalid
            ? Border.all(color: p.statusDangerFg, width: 1.5)
            : Border.all(color: p.borderDefault),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: context.eventRadii.lg,
            child: SizedBox(
              width: 56.r,
              height: 56.r,
              child: (image != null && image!.isNotEmpty)
                  ? AppNetworkImage(imageUrl: image!, fit: BoxFit.cover)
                  : ColoredBox(
                      color: p.bgSurfaceRaised,
                      child: Center(
                        child: PhosphorIcon(
                          PhosphorIconsFill.gift,
                          size: 24.r,
                          color: p.actionPrimaryBg,
                        ),
                      ),
                    ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.eventText
                      .style(EventTextKind.labelLg)
                      .copyWith(color: p.textPrimary),
                ),
                SizedBox(height: 4.h),
                PrizePoints(points: unitPoints),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          trailing,
        ],
      ),
    );
  }
}

/// Confirmed-request control: "×n" plus one red outlined button (minus, or
/// x at 1 to remove). Reduce-only: a confirmed request can't grow.
class ReservationRowControl extends StatelessWidget {
  final int quantity;

  /// A change is saving: dims the button, blocks taps, shows a spinner.
  final bool isBusy;

  /// Called with the NEW quantity. When [quantity] is 1 this fires with 0,
  /// which the provider routes to a line removal.
  final void Function(int nextQuantity) onChanged;

  const ReservationRowControl({
    super.key,
    required this.quantity,
    required this.onChanged,
    this.isBusy = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final isLast = quantity <= 1;
    final danger = p.statusDangerFg.withValues(alpha: isBusy ? 0.4 : 1);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '×$quantity',
          style: context.eventText
              .style(EventTextKind.labelMd)
              .copyWith(color: p.textSecondary),
        ),
        SizedBox(width: 12.w),
        GestureDetector(
          onTap: isBusy ? null : () => onChanged(quantity - 1),
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: 28.r,
            height: 28.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: context.eventRadii.full,
              border: Border.all(color: p.statusDangerBorder, width: 1.5),
            ),
            child: isBusy
                ? SizedBox(
                    width: 13.r,
                    height: 13.r,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(danger),
                    ),
                  )
                : PhosphorIcon(
                    isLast ? PhosphorIconsBold.x : PhosphorIconsBold.minus,
                    size: 14.r,
                    color: danger,
                  ),
          ),
        ),
      ],
    );
  }
}

/// Draft request control: the compact stepper.
class SelectionRowControl extends StatelessWidget {
  final int quantity;

  /// Null at the prize's max, which dims "+".
  final VoidCallback? onIncrement;
  final VoidCallback onDecrement;

  /// Debounced save pending: spinner without blocking taps (as on the grid).
  final bool isSyncing;

  const SelectionRowControl({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.isSyncing = false,
  });

  @override
  Widget build(BuildContext context) {
    return PrizeQuantityStepper(
      quantity: quantity,
      compact: true,
      onIncrement: onIncrement,
      onDecrement: onDecrement,
      isSyncing: isSyncing,
    );
  }
}
