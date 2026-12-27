import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/fwz_spinner.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/features/activation_operate/view/widgets/operate_slot_available_label.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// "Call next player" card with the free waiting-slot count.
class OperateCallNextCard extends StatelessWidget {
  /// Free waiting-area slots, computed by the view model.
  final int availableSlots;

  /// Waiting-area capacity (GET /activations/assigned).
  final int waitingAreaCapacity;
  final bool isLoading;

  /// False: shown disabled (queue empty or waiting area full); a tap still
  /// rechecks and explains.
  final bool isEnabled;
  final VoidCallback onTap;

  const OperateCallNextCard({
    super.key,
    required this.availableSlots,
    required this.waitingAreaCapacity,
    required this.isLoading,
    this.isEnabled = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final primary = Theme.of(context).colorScheme.primary;
    final accent = isEnabled ? primary : context.appColors.hint;
    final bg = isEnabled
        ? primary.withValues(alpha: 0.12)
        : context.appColors.border.withValues(alpha: 0.35);
    final border = isEnabled ? primary : context.appColors.border;
    final subtitleColor = isEnabled
        ? context.appColors.ink
        : context.appColors.hint;

    return GestureDetector(
      onTap: isLoading ? null : onTap,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Bottom-only glow: a blurred bar behind the bottom edge, so the
          // blur doesn't wrap the other edges like a BoxShadow would.
          if (isEnabled)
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
              // Thick border by design (others here are ~1)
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
                        l10n.operateCallNextButton,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w900,
                          color: accent,
                          height: 1.1,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      OperateSlotAvailableLabel(
                        available: availableSlots,
                        capacity: waitingAreaCapacity,
                        color: subtitleColor,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
