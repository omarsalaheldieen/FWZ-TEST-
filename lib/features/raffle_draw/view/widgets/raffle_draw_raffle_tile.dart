import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/data/models/raffle/raffle_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Raffle-picker tile: border-only look (the dark fill nearly matches the
/// page), title and total prize quantity.
class RaffleDrawRaffleTile extends StatelessWidget {
  final RaffleModel raffle;
  final VoidCallback onTap;
  const RaffleDrawRaffleTile({
    super.key,
    required this.raffle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bg = context.appColors.surface;
    final border = context.appColors.border;
    final textColor = context.appColors.ink;
    final subText = context.appColors.hint;
    final iconColor = context.appColors.hint;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    raffle.title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  // Qty: total prize units, not distinct prizes
                  SizedBox(height: 4.h),
                  Text(
                    l10n.raffleDrawQtyLabel(raffle.totalPrizeQuantity),
                    style: TextStyle(fontSize: 12.sp, color: subText),
                  ),
                ],
              ),
            ),
            Icon(PhosphorIconsBold.caretRight, size: 16.r, color: iconColor),
          ],
        ),
      ),
    );
  }
}
