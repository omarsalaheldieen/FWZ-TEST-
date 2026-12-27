import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/data/models/raffle_draw/raffle_draw_entry_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Pool search result: the name plus an outlined "Draw" pill (only the pill
/// draws).
class RaffleDrawSearchResultRow extends StatelessWidget {
  final RaffleDrawUserRef member;
  final bool isLoading;
  final VoidCallback onDraw;
  const RaffleDrawSearchResultRow({
    super.key,
    required this.member,
    required this.isLoading,
    required this.onDraw,
  });

  @override
  Widget build(BuildContext context) {
    final bg = context.appColors.surface;
    final border = context.appColors.border;
    final textColor = context.appColors.ink;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              member.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w900,
                color: textColor,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          _DrawPillButton(
            isLoading: isLoading,
            onTap: isLoading ? null : onDraw,
          ),
        ],
      ),
    );
  }
}

class _DrawPillButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback? onTap;
  const _DrawPillButton({required this.isLoading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor = context.appColors.ink;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 84.w,
        height: 40.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary,
            width: 1.5,
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 16.r,
                height: 16.r,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Theme.of(context).colorScheme.primary,
                ),
              )
            : Text(
                l10n.raffleDrawDrawButton,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
      ),
    );
  }
}
