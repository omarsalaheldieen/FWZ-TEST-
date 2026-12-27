import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

class AvatarPhotoSheet extends StatelessWidget {
  final VoidCallback onTakePhoto;
  final VoidCallback onChooseFromLibrary;
  final VoidCallback? onRemovePhoto;

  const AvatarPhotoSheet({
    super.key,
    required this.onTakePhoto,
    required this.onChooseFromLibrary,
    this.onRemovePhoto,
  });

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onTakePhoto,
    required VoidCallback onChooseFromLibrary,
    VoidCallback? onRemovePhoto,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => AvatarPhotoSheet(
        onTakePhoto: onTakePhoto,
        onChooseFromLibrary: onChooseFromLibrary,
        onRemovePhoto: onRemovePhoto,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;
    final sheetBg = context.eventColorOr(
      (p) => p.bgCanvas,
      fwz: () => isDark ? AppColors.darkBg : Colors.white,
    );
    final borderColor = context.eventColorOr((p) => p.borderDefault, fwz: () => isDark
        ? AppColors.darkBorderColor
        : AppColors.lightBorderColor);
    final subColor = context.eventColorOr((p) => p.textSecondary, fwz: () => isDark ? AppColors.darkSubText : AppColors.lightSubText);
    final textColor = context.eventColorOr((p) => p.textPrimary, fwz: () => theme.colorScheme.onPrimary);

    // Indented divider, aligned with the icons
    Widget indentedDivider() => Padding(
      padding: EdgeInsets.only(left: 25.w, right: 25.w),
      child: Divider(color: borderColor, height: 1, thickness: 1),
    );

    return Container(
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: context.eventRadii.topOr(EventRadiusToken.xxxl, fwz: 24),
        border: Border(
          top: BorderSide(color: borderColor.withValues(alpha: 0.4), width: 1),
        ),
      ),
      padding: EdgeInsets.only(top: 12.h),
      child: AppSafeArea(
        top: false,
        pinnedButton: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(bottom: 20.h),
              decoration: BoxDecoration(
                color: context.eventColorOr((p) => p.textSecondary, fwz: () => theme.colorScheme.onSecondaryContainer).withValues(
                  alpha: 0.3,
                ),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),

            // Title
            Text(
              l10n.avatarSheetTitle,
              style: context.eventText.or(EventTextKind.displayMd, fwz: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                fontSize: 22.sp,
                color: textColor,
              ))?.copyWith(color: textColor),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 6.h),

            // Subtitle
            Text(
              l10n.avatarSheetSubtitle,
              style: context.eventText.or(EventTextKind.bodyMd, fwz: theme.textTheme.bodyMedium?.copyWith(
                color: subColor,
                fontWeight: FontWeight.w400,
              ))?.copyWith(color: subColor),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),

            // Take Photo — no divider above (first item)
            _OptionRow(
              icon: PhosphorIconsBold.camera,
              label: l10n.avatarTakePhoto,
              iconColor: subColor,
              textColor: textColor,
              onTap: () {
                Navigator.of(context).pop();
                onTakePhoto();
              },
            ),

            // Indented divider between rows
            indentedDivider(),

            // Choose from Library
            _OptionRow(
              icon: PhosphorIconsBold.image,
              label: l10n.avatarChooseFromLibrary,
              iconColor: subColor,
              textColor: textColor,
              onTap: () {
                Navigator.of(context).pop();
                onChooseFromLibrary();
              },
            ),

            // Remove Current Photo — only when avatar exists
            if (onRemovePhoto != null) ...[
              indentedDivider(),
              _OptionRow(
                icon: PhosphorIconsBold.xCircle,
                label: l10n.avatarRemovePhoto,
                iconColor: context.eventColorOr((p) => p.statusDangerFg, fwz: () => AppColors.error),
                textColor: context.eventColorOr((p) => p.statusDangerFg, fwz: () => AppColors.error),
                onTap: () {
                  Navigator.of(context).pop();
                  onRemovePhoto!();
                },
              ),
            ],

            SizedBox(height: 12.h),

            // Cancel button — full-width, red outlined
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: SizedBox(
                width: double.infinity,
                height: 52.h,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: context.eventRadii.or(
                        EventRadiusToken.md,
                        fwz: 14,
                      ),
                      side: BorderSide(
                        color: context.eventColorOr(
                          (p) => p.borderStrong,
                          fwz: () => AppColors.error.withValues(alpha: 0.6),
                        ),
                        width: 1.2,
                      ),
                    ),
                  ),
                  child: Text(
                    l10n.avatarCancel,
                    style: context.eventText.or(EventTextKind.buttonLg, fwz: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.error,
                    ))?.copyWith(
                      color: context.eventColorOr(
                        (p) => p.textPrimary,
                        fwz: () => AppColors.error,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Small gap; AppSafeArea owns the real bottom clearance.
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color textColor;
  final VoidCallback onTap;

  const _OptionRow({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
        child: Row(
          children: [
            PhosphorIcon(icon, size: 22.r, color: iconColor),
            SizedBox(width: 14.w),
            Text(
              label,
              style: context.eventText.or(EventTextKind.bodyLgMedium, fwz: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
                color: textColor,
              ))?.copyWith(color: textColor),
            ),
          ],
        ),
      ),
    );
  }
}
