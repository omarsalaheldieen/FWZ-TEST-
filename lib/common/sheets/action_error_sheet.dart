import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Shows the sheet; it closes itself on the button unless
/// [onButtonPressed] is given. [accentColor] defaults to the danger colour.
Future<void> showActionErrorSheet(
  BuildContext context, {
  required String title,
  required String subtitle,
  IconData icon = PhosphorIconsBold.warningCircle,
  Color? accentColor,
  String? buttonText,
  VoidCallback? onButtonPressed,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ActionErrorSheet(
      accentColor: accentColor,
      icon: icon,
      title: title,
      subtitle: subtitle,
      buttonText: buttonText,
      onButtonPressed: onButtonPressed,
    ),
  );
}

/// Action-failure sheet in the open theme: tinted icon badge, title,
/// message and one button in the accent colour.
class ActionErrorSheet extends StatelessWidget {
  final Color? accentColor;
  final IconData icon;
  final String title;
  final String subtitle;
  final String? buttonText;
  final VoidCallback? onButtonPressed;

  const ActionErrorSheet({
    super.key,
    this.accentColor,
    this.icon = PhosphorIconsBold.warningCircle,
    required this.title,
    required this.subtitle,
    this.buttonText,
    this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final accent =
        accentColor ??
        context.eventColorOr((p) => p.statusDangerFg, fwz: () => c.danger);

    return Container(
      decoration: BoxDecoration(
        color: context.eventColorOr((p) => p.bgSurface, fwz: () => c.surface),
        borderRadius: context.eventRadii.topOr(EventRadiusToken.xxl, fwz: 24),
      ),
      padding: EdgeInsets.fromLTRB(32.w, 12.h, 32.w, 8.h),
      child: AppSafeArea(
        top: true,
        pinnedButton: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(bottom: 12.h),
              decoration: BoxDecoration(
                color: context.eventColorOr(
                  (p) => p.bgSurfaceRaised,
                  fwz: () => c.sheetHandle,
                ),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 20.h),
            Container(
              width: 96.r,
              height: 96.r,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.10),
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.full,
                  fwz: 999,
                ),
              ),
              child: Icon(icon, size: 48.r, color: accent),
            ),
            SizedBox(height: 24.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.eventText
                  .or(
                    EventTextKind.displaySm,
                    fwz: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w900,
                      color: context.eventColorOr(
                        (p) => p.textPrimary,
                        fwz: () => c.ink,
                      ),
                      height: 1.2,
                    ),
                  )
                  .copyWith(
                    color: context.eventColorOr(
                      (p) => p.textPrimary,
                      fwz: () => c.ink,
                    ),
                  ),
            ),
            SizedBox(height: 8.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: context.eventText
                  .or(
                    EventTextKind.bodyMd,
                    fwz: TextStyle(
                      fontSize: 15.sp,
                      color: context.eventColorOr(
                        (p) => p.textTertiary,
                        fwz: () => c.hint,
                      ),
                      height: 1.5,
                    ),
                  )
                  .copyWith(
                    color: context.eventColorOr(
                      (p) => p.textTertiary,
                      fwz: () => c.hint,
                    ),
                  ),
            ),
            SizedBox(height: 28.h),
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton(
                onPressed: onButtonPressed ?? () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: context.eventColorOr(
                    (p) => p.textOnPrimary,
                    fwz: () => c.onAccent,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: context.eventRadii.or(
                      EventRadiusToken.md,
                      fwz: 12,
                    ),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  buttonText ?? l10n.close,
                  style: context.eventText.or(
                    EventTextKind.buttonLg,
                    fwz: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }
}
