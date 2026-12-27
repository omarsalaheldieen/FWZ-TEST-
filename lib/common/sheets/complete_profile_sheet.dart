import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Asks the user to add first/last name before a paid action, then opens
/// Personal Info.
class CompleteProfileSheet extends StatelessWidget {
  const CompleteProfileSheet._();

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CompleteProfileSheet._(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final accent = context.eventColorOr(
      (p) => p.actionPrimaryBg,
      fwz: () => theme.colorScheme.primary,
    );
    // Darker accent in light mode so it stays legible.
    final accentText = isDark
        ? accent
        : context.eventColorOr(
            (p) => p.actionPrimaryBg,
            fwz: () => theme.colorScheme.secondary,
          );
    final mutedColor = context.eventColorOr(
      (p) => p.textSecondary,
      fwz: () => theme.colorScheme.onSecondaryContainer,
    );

    return Container(
      padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 0),
      decoration: BoxDecoration(
        color: context.eventColorOr(
          (p) => p.bgCanvas,
          fwz: () => theme.scaffoldBackgroundColor,
        ),
        borderRadius: context.eventRadii.topOr(EventRadiusToken.xxl, fwz: 24),
      ),
      child: AppSafeArea(
        top: true,
        pinnedButton: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: context.eventColorOr(
                  (p) => p.borderDefault,
                  fwz: () => theme.colorScheme.outline,
                ),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 24.h),

            // Icon badge
            Container(
              width: 96.r,
              height: 96.r,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.full,
                  fwz: 999,
                ),
              ),
              child: Center(
                child: PhosphorIcon(
                  PhosphorIconsBold.shieldCheck,
                  size: 64.r,
                  color: accentText,
                ),
              ),
            ),
            SizedBox(height: 20.h),

            // Title
            Text(
              l10n.cartCompleteProfileTitle,
              textAlign: TextAlign.center,
              style: context.eventText
                  .or(
                    EventTextKind.displaySm,
                    fwz: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      fontSize: 28.sp,
                      color: isDark
                          ? AppColors.darkText
                          : const Color(0xFF0C0C1C),
                    ),
                  )
                  ?.copyWith(
                    color: context.eventColorOr(
                      (p) => p.textPrimary,
                      fwz: () =>
                          isDark ? AppColors.darkText : const Color(0xFF0C0C1C),
                    ),
                  ),
            ),
            SizedBox(height: 8.h),

            // Body
            Text(
              l10n.cartCompleteProfileBody,
              textAlign: TextAlign.center,
              style: context.eventText
                  .or(
                    EventTextKind.bodyMd,
                    fwz: theme.textTheme.bodyMedium?.copyWith(
                      color: mutedColor,
                      fontSize: 16.sp,
                      height: 1.5,
                    ),
                  )
                  ?.copyWith(color: mutedColor),
            ),
            SizedBox(height: 28.h),

            // Edit profile: pop first so back returns to the caller
            CustomButton(
              text: l10n.cartCompleteProfileButton,
              onPressed: () {
                Navigator.of(context).pop();
                context.push(AppRoutes.personalInfo);
              },
            ),
            SizedBox(height: 10.h),
          ],
        ),
      ),
    );
  }
}
