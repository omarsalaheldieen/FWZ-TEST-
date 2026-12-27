import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/avatar_image.dart';
import 'package:fwz/common/layout/top_bar_icon_button.dart';
import 'package:fwz/features/staff_home/view/widgets/staff_sign_out_sheet.dart';
import 'package:fwz/features/staff_home/view_model/staff_home_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Staff top bar: avatar, name and role labels, an animated theme toggle and
/// logout (shared TopBarIconButton). Fades and slides in once on mount.
class StaffTopBar extends StatelessWidget {
  const StaffTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vm = context.watch<StaffHomeViewModel>();
    final l10n = AppLocalizations.of(context)!;
    final primary = theme.colorScheme.primary;
    final subText = theme.colorScheme.onSecondaryContainer;
    final roleLabels = vm.roleLabels(l10n);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * -18.h),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Avatar
            Container(
              width: 48.r,
              height: 48.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: primary, width: 2),
              ),
              child: AvatarImage(size: 48.r, iconSize: 24.r),
            ),
            SizedBox(width: 12.w),

            // Name and roles
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vm.displayName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onPrimary,
                      height: 1.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    roleLabels.isNotEmpty
                        ? roleLabels.join(' \u00b7 ')
                        : l10n.staffHomeModeLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: subText,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            SizedBox(width: 8.w),

            // Theme toggle (cross-fades and rotates between sun and moon)
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: RotationTransition(
                    turns: Tween<double>(
                      begin: 0.75,
                      end: 1,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: TopBarIconButton(
                key: ValueKey(vm.isDarkMode),
                icon: vm.isDarkMode
                    ? PhosphorIconsBold.sun
                    : PhosphorIconsBold.moon,
                onTap: () => vm.toggleTheme(),
              ),
            ),
            SizedBox(width: 8.w),

            // Logout
            TopBarIconButton(
              icon: PhosphorIconsBold.signOut,
              iconColor: theme.colorScheme.error,
              onTap: () => showStaffSignOutSheet(context),
            ),
          ],
        ),
      ),
    );
  }
}
