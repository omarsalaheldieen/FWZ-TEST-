import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_page_header.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Full-width danger "Revoke all" button with a loading spinner.
class DevicesRevokeAllButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final bool isEnabled;
  final VoidCallback onTap;

  const DevicesRevokeAllButton({
    super.key,
    required this.label,
    required this.isLoading,
    required this.isEnabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final fg = context.eventColorOr((p) => p.textOnPrimary, fwz: () => c.onAccent);

    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        height: 56.h,
        decoration: BoxDecoration(
          color: isEnabled ? context.eventColorOr((p) => p.statusDangerFg, fwz: () => c.danger) : context.eventColorOr((p) => p.statusDangerFg, fwz: () => c.danger).withValues(alpha: 0.5),
          borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 16),
        ),
        child: Center(
          child: isLoading
              ? SizedBox(
                  width: 22.r,
                  height: 22.r,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: fg),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PhosphorIcon(
                      PhosphorIconsBold.signOut,
                      size: 18.r,
                      color: fg,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      label.toUpperCase(),
                      style: appButtonTextStyle(
                        context,
                        color: fg,
                      )?.copyWith(fontSize: 14.sp),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
