import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/auth_gate.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Bottom sheet asking a guest to log in or sign up before an action.
class LoginRequiredSheet extends StatelessWidget {
  final String returnTo;

  const LoginRequiredSheet({super.key, required this.returnTo});

  static Future<void> show(BuildContext context, {required String returnTo}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LoginRequiredSheet(returnTo: returnTo),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = context.eventColorOr(
      (p) => p.bgCanvas,
      fwz: () => isDark ? AppColors.darkBg : Colors.white,
    );
    final textColor = context.eventColorOr(
      (p) => p.textPrimary,
      fwz: () => isDark ? AppColors.darkText : AppColors.lightText,
    );
    final subText = context.eventColorOr(
      (p) => p.textSecondary,
      fwz: () => isDark ? AppColors.darkSubText : AppColors.lightSubText,
    );
    final border = context.eventColorOr(
      (p) => p.borderDefault,
      fwz: () =>
          isDark ? AppColors.darkBorderColor : AppColors.lightBorderColor,
    );
    final accent = context.eventColorOr(
      (p) => p.actionPrimaryBg,
      fwz: () => Theme.of(context).colorScheme.primary,
    );

    // The sheet's own context dies on pop; route from the navigator's.
    void go(void Function(BuildContext) open) {
      final navigatorContext = Navigator.of(
        context,
        rootNavigator: true,
      ).context;
      Navigator.of(context).pop();
      open(navigatorContext);
    }

    return Container(
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: context.eventRadii.topOr(EventRadiusToken.xxl, fwz: 24),
      ),
      padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 12.h),
      child: AppSafeArea(
        top: false,
        pinnedButton: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(bottom: 20.h),
              decoration: BoxDecoration(
                color: border,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            Container(
              width: 88.r,
              height: 88.r,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.full,
                  fwz: 999,
                ),
              ),
              child: Icon(PhosphorIconsBold.lockKey, size: 42.r, color: accent),
            ),
            SizedBox(height: 20.h),
            Text(
              l10n.authGateTitle,
              textAlign: TextAlign.center,
              style: context.eventText
                  .or(
                    EventTextKind.displaySm,
                    fwz: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w900,
                      color: textColor,
                      height: 1.15,
                    ),
                  )
                  .copyWith(color: textColor),
            ),
            SizedBox(height: 8.h),
            Text(
              l10n.authGateMessage,
              textAlign: TextAlign.center,
              style: context.eventText
                  .or(
                    EventTextKind.bodySmLoose,
                    fwz: TextStyle(
                      fontSize: 13.sp,
                      color: subText,
                      height: 1.4,
                    ),
                  )
                  .copyWith(color: subText),
            ),
            SizedBox(height: 24.h),
            CustomButton(
              text: l10n.authGateLogin,
              icon: Icons.login_rounded,
              iconLeading: true,
              onPressed: () =>
                  go((ctx) => AuthGate.openLogin(ctx, returnTo: returnTo)),
            ),
            SizedBox(height: 10.h),
            CustomButton(
              text: l10n.authGateSignup,
              buttonColor: Colors.transparent,
              textColor: textColor,
              borderColor: border,
              onPressed: () =>
                  go((ctx) => AuthGate.openSignup(ctx, returnTo: returnTo)),
            ),
            SizedBox(height: 4.h),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                l10n.authGateNotNow,
                style: context.eventText
                    .or(
                      EventTextKind.buttonMd,
                      fwz: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: subText,
                      ),
                    )
                    .copyWith(color: subText),
              ),
            ),
            SizedBox(height: 4.h),
          ],
        ),
      ),
    );
  }
}
