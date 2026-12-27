import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/data/models/raffle_draw/raffle_draw_entry_model.dart';
import 'package:material_ui/material_ui.dart';

/// Read-only row in the global Winners List (grouped by prize by the
/// caller): the winner's name and the resolve note, or a dash when empty.
class RaffleDrawGlobalWinnerRow extends StatelessWidget {
  final RaffleDrawEntryModel entry;
  const RaffleDrawGlobalWinnerRow({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final bg = context.appColors.surface;
    final border = context.appColors.border;
    final nameColor = context.appColors.ink;
    final prizeColor = context.appColors.inkMuted;

    // note is optional; empty shows a dash
    final noteText = (entry.note != null && entry.note!.trim().isNotEmpty)
        ? entry.note!.trim()
        : '\u2014';

    return Container(
      height: 44.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              entry.user?.label ?? '\u2014',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontSize: 14.sp,
                color: nameColor,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Flexible(
            child: Text(
              noteText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: TextStyle(fontSize: 12.sp, color: prizeColor),
            ),
          ),
        ],
      ),
    );
  }
}
