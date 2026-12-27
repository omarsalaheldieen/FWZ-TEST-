import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/data/models/prize/redemption_review_model.dart';
import 'package:fwz/features/redemption_review/view_model/redemption_review_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Itemized review sheet. Resolves true when Redeem is tapped, false or
/// null when cancelled; with no items it shows only Close.
Future<bool?> showRedemptionConfirmSheet(
  BuildContext context, {
  required RedemptionReviewViewModel viewModel,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _RedemptionConfirmSheet(viewModel: viewModel),
  );
}

class _RedemptionConfirmSheet extends StatelessWidget {
  final RedemptionReviewViewModel viewModel;

  const _RedemptionConfirmSheet({required this.viewModel});

  // Just closes; the caller opens the Yes/No sheet afterwards
  void _handleRedeem(BuildContext context) {
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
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

    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, _) {
        final review = viewModel.review;
        if (review == null) return const SizedBox.shrink();
        final hasItems = review.items.isNotEmpty;
        final hasEnoughPoints = review.balance >= review.totalPoints;

        return Container(
          decoration: BoxDecoration(
            color: sheetBg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            border: Border(
              top: BorderSide(color: border.withValues(alpha: 0.4)),
            ),
          ),
          constraints: BoxConstraints(maxHeight: 0.88.sh),
          child: AppSafeArea(
            top: false,
            pinnedButton: true,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: handle.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Attendee header
                  Row(
                    children: [
                      _UserAvatar(
                        avatarUrl: review.user.avatar,
                        label: review.user.label,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              review.user.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w900,
                                color: titleColor,
                              ),
                            ),
                            Text(
                              l10n.redemptionConfirmBalanceLabel(
                                review.balance,
                              ),
                              style: TextStyle(fontSize: 12.sp, color: subText),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),

                  Text(
                    l10n.redemptionConfirmSheetTitle,
                    style: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w900,
                      color: titleColor,
                    ),
                  ),
                  SizedBox(height: 12.h),

                  if (!hasItems) ...[
                    // No items: a normal outcome, shown in this sheet
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 20.h,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: rowBorder),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            PhosphorIconsBold.info,
                            size: 24.r,
                            color: subText,
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            l10n.redemptionConfirmNoItemsMessage,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13.sp, color: subText),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    // Item rows
                    for (final item in review.items) ...[
                      _RedemptionItemRow(
                        item: item,
                        rowBorder: rowBorder,
                        titleColor: titleColor,
                        subText: subText,
                        l10n: l10n,
                      ),
                      SizedBox(height: 8.h),
                    ],

                    // Total
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.h,
                      ),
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
                            l10n.redemptionConfirmTotalValue(
                              review.totalPoints,
                            ),
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (!hasEnoughPoints) ...[
                      SizedBox(height: 12.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(12.r),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.1),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.4),
                          ),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              PhosphorIconsBold.warningCircle,
                              size: 18.r,
                              color: AppColors.error,
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Text(
                                l10n.redemptionConfirmInsufficientPoints,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],

                  SizedBox(height: 20.h),
                  // Redeem: hidden with no items; disabled (not hidden)
                  // when points fall short, so staff can see why
                  if (hasItems) ...[
                    CustomButton(
                      text: l10n.redemptionConfirmRedeemButton,
                      isEnabled: hasEnoughPoints,
                      onPressed: !hasEnoughPoints
                          ? null
                          : () => _handleRedeem(context),
                    ),
                    SizedBox(height: 8.h),
                  ],
                  CustomButton(
                    text: hasItems
                        ? l10n.redemptionConfirmCancelButton
                        : l10n.redemptionConfirmCloseButton,
                    buttonColor: Colors.transparent,
                    textColor: titleColor,
                    borderColor: theme.colorScheme.primary,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Small dot before a badge label (like the scan screen's status pill).
class _BadgeDot extends StatelessWidget {
  final Color color;

  const _BadgeDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6.r,
      height: 6.r,
      margin: EdgeInsets.only(right: 5.w),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _RedemptionItemRow extends StatelessWidget {
  final RedemptionReviewItem item;
  final Color rowBorder;
  final Color titleColor;
  final Color subText;
  final AppLocalizations l10n;

  const _RedemptionItemRow({
    required this.item,
    required this.rowBorder,
    required this.titleColor,
    required this.subText,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Available: the redemptionAvailable tokens; unavailable: theme roles
    final Color badgeBg;
    final Color badgeBorder;
    final Color badgeText;
    if (item.isActive) {
      badgeBg = AppColors.redemptionAvailableBg.withValues(alpha: 0.25);
      badgeBorder = AppColors.redemptionAvailableBorder.withValues(alpha: 0.5);
      badgeText = AppColors.redemptionAvailableText;
    } else {
      badgeBg = theme.colorScheme.primary.withValues(alpha: 0.16);
      badgeBorder = theme.colorScheme.secondary;
      badgeText = theme.colorScheme.primary;
    }
    final badgeLabel = item.isActive
        ? l10n.redemptionConfirmAvailableBadge
        : l10n.redemptionConfirmUnavailableBadge;

    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        border: Border.all(color: rowBorder),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: AppNetworkImage(
              imageUrl: item.image,
              width: 50.r,
              height: 50.r,
              errorWidget: Container(
                width: 50.r,
                height: 50.r,
                alignment: Alignment.center,
                color: AppColors.darkDisabled,
                child: Text(
                  item.title.isNotEmpty ? item.title[0].toUpperCase() : '?',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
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
                  l10n.redemptionConfirmQtyLine(item.quantity, item.unitPoints),
                  style: TextStyle(fontSize: 12.sp, color: subText),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: badgeBg,
              border: Border.all(color: badgeBorder),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _BadgeDot(color: badgeText),
                Text(
                  badgeLabel,
                  style: TextStyle(fontSize: 10.sp, color: badgeText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  final String? avatarUrl;
  final String label;

  const _UserAvatar({required this.avatarUrl, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipOval(
      child: AppNetworkImage(
        imageUrl: avatarUrl,
        width: 44.r,
        height: 44.r,
        shape: BoxShape.circle,
        errorWidget: Container(
          width: 44.r,
          height: 44.r,
          alignment: Alignment.center,
          color: theme.colorScheme.primary,
          child: Text(
            label.isNotEmpty ? label[0].toUpperCase() : '?',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w900,
              color: AppColors.textOnPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
