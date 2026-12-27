import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/data/models/prize/redemption_review_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Success sheet after a confirmed redemption: the server's confirmed line
/// items with "Redeemed" badges and its totalPointsSpent.
Future<void> showRedemptionSuccessSheet(
  BuildContext context, {
  required RedemptionConfirmResultModel result,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _RedemptionSuccessSheet(result: result),
  );
}

class _RedemptionSuccessSheet extends StatelessWidget {
  final RedemptionConfirmResultModel result;

  const _RedemptionSuccessSheet({required this.result});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;
    final sheetBg = isDark ? AppColors.darkLayer1 : Colors.white;
    final border = isDark
        ? AppColors.darkBorderColor
        : AppColors.lightBorderColor;
    final handle = isDark
        ? AppColors.operateSheetDragHandleDark
        : AppColors.operateSheetDragHandleLight;
    final titleColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subText = isDark ? AppColors.darkSubText : AppColors.lightSubText;
    final rowBorder = isDark
        ? AppColors.darkBorderColor
        : AppColors.lightBorderColor;
    final primary = theme.colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        border: Border(top: BorderSide(color: border.withValues(alpha: 0.4))),
      ),
      constraints: BoxConstraints(maxHeight: 0.88.sh),
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        top: 12.h,
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: AppSafeArea(
        top: true,
        pinnedButton: true,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                margin: EdgeInsets.only(bottom: 12.h),
                decoration: BoxDecoration(
                  color: handle.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              SizedBox(height: 20.h),

              Container(
                width: 88.r,
                height: 88.r,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: PhosphorIcon(
                    PhosphorIconsBold.gift,
                    size: 44.r,
                    color: primary,
                  ),
                ),
              ),
              SizedBox(height: 20.h),

              Text(
                l10n.redemptionConfirmSuccessTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w900,
                  color: titleColor,
                ),
              ),
              SizedBox(height: 8.h),

              Text(
                l10n.redemptionConfirmSuccessMessage,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.sp, color: subText, height: 1.5),
              ),
              SizedBox(height: 20.h),

              // Confirmed items, from the server response
              for (final item in result.items) ...[
                _RedeemedItemRow(
                  item: item,
                  rowBorder: rowBorder,
                  titleColor: titleColor,
                  subText: subText,
                  l10n: l10n,
                ),
                SizedBox(height: 8.h),
              ],

              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                decoration: BoxDecoration(
                  border: Border.all(color: rowBorder),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.redemptionConfirmTotalLabel,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        color: titleColor,
                      ),
                    ),
                    Text(
                      l10n.redemptionConfirmTotalValue(result.totalPointsSpent),
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w900,
                        color: primary,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24.h),
              CustomButton(
                text: l10n.redemptionConfirmCloseButton,
                onPressed: () => Navigator.of(context).pop(),
              ),
              SizedBox(height: 8.h),
            ],
          ),
        ),
      ),
    );
  }
}

/// Confirmed line: like the confirm sheet's row, with a gift icon (the
/// response has no image) and a "Redeemed" badge.
class _RedeemedItemRow extends StatelessWidget {
  final RedemptionConfirmItem item;
  final Color rowBorder;
  final Color titleColor;
  final Color subText;
  final AppLocalizations l10n;

  const _RedeemedItemRow({
    required this.item,
    required this.rowBorder,
    required this.titleColor,
    required this.subText,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        border: Border.all(color: rowBorder),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.redemptionAvailableBg.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              PhosphorIconsBold.gift,
              size: 20.r,
              color: AppColors.redemptionAvailableBorder,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w900,
                    color: titleColor,
                  ),
                ),
                Text(
                  l10n.redemptionConfirmQtyLine(
                    item.quantity,
                    item.pointsSpent,
                  ),
                  style: TextStyle(fontSize: 12.sp, color: subText),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: AppColors.redemptionAvailableBg.withValues(alpha: 0.25),
              border: Border.all(
                color: AppColors.redemptionAvailableBorder.withValues(
                  alpha: 0.5,
                ),
              ),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6.r,
                  height: 6.r,
                  margin: EdgeInsets.only(right: 5.w),
                  decoration: BoxDecoration(
                    color: AppColors.redemptionAvailableBorder,
                    shape: BoxShape.circle,
                  ),
                ),
                Text(
                  l10n.redemptionSuccessRedeemedBadge,
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: AppColors.redemptionAvailableText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
