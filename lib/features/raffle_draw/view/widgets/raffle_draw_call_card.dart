import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/fwz_spinner.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// "Draw a lucky one" card in OperateCallNextCard's shell. A tap always
/// draws at random; manual draws go through search.
class RaffleDrawCallCard extends StatelessWidget {
  final int poolSize;
  final bool isLoading;
  final VoidCallback onTap;

  const RaffleDrawCallCard({
    super.key,
    required this.poolSize,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = Theme.of(context).colorScheme.primary;
    final bg = Theme.of(context).colorScheme.primary.withValues(alpha: 0.12);
    final border = Theme.of(context).colorScheme.primary;
    final subtitleColor = context.appColors.ink;

    return GestureDetector(
      onTap: isLoading ? null : onTap,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Bottom-only glow: a thin shadow bar behind the bottom edge
          Positioned(
            left: 16.w,
            right: 16.w,
            bottom: 0,
            child: Container(
              height: 6.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.5),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 18.h, horizontal: 24.w),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12.r),
              // Deliberately thick border, as on OperateCallNextCard
              border: Border.all(color: border, width: 4),
            ),
            child: isLoading
                ? Center(
                    child: FwzSpinner(size: 28.r, color: accent),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        l10n.raffleDrawFabLabel,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w900,
                          color: accent,
                          height: 1.1,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        l10n.raffleDrawPoolSize(poolSize),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12.sp, color: subtitleColor),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
