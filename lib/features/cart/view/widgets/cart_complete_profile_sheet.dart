import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Asks for first/last name (required to order), then opens Personal Info.
class CartCompleteProfileSheet extends StatelessWidget {
  const CartCompleteProfileSheet._();

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CartCompleteProfileSheet._(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;
    final accent = p.actionPrimaryBg;
    // Accent as text: the palette's legible variant in both modes
    final accentText = p.textAccent;
    final mutedColor = p.textSecondary;

    return Container(
      padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 0),
      decoration: BoxDecoration(
        color: context.eventColors.bgCanvas,
        borderRadius: context.eventRadii.top(EventRadiusToken.xxl),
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
                color: context.eventColors.borderDefault,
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
                borderRadius: context.eventRadii.full,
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
                  .style(EventTextKind.displayMd)
                  .copyWith(color: p.textPrimary),
            ),
            SizedBox(height: 8.h),

            // Body
            Text(
              l10n.cartCompleteProfileBody,
              textAlign: TextAlign.center,
              style: context.eventText
                  .style(EventTextKind.bodyLg)
                  .copyWith(color: mutedColor),
            ),
            SizedBox(height: 28.h),

            // Edit profile: pop first so back returns to the cart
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
