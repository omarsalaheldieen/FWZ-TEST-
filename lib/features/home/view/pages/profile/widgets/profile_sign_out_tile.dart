import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/sheets/confirm_action_sheet.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/home/view/pages/profile/profile_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Full-width outlined Sign Out button that confirms in the current
/// theme; the More tab stays, as a guest.
class ProfileSignOutTile extends StatelessWidget {
  final Color iconColor;
  final Color border;

  const ProfileSignOutTile({
    super.key,
    required this.iconColor,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final redColor = context.eventColorOr((p) => p.statusDangerFg, fwz: () => context.appColors.danger);

    return GestureDetector(
      onTap: () => _showSheet(context),
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 52.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.eventColorOr((p) => p.bgSurface, fwz: () => Theme.of(context).colorScheme.secondaryContainer),
          borderRadius: context.eventRadii.or(EventRadiusToken.lg, fwz: 12),
          border: Border.all(color: border, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(
              PhosphorIconsRegular.signOut,
              size: 20.r,
              color: redColor,
            ),
            SizedBox(width: 4.w),
            Text(
              l10n.profileSignOut,
              style: context.eventText.or(EventTextKind.bodyMd, fwz: theme.textTheme.titleMedium?.copyWith(
                color: redColor,
                fontSize: 16.sp,
                fontWeight: FontWeight.w400,
              ))?.copyWith(color: redColor),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showSheet(BuildContext context) {
    final vm = context.read<ProfileViewModel>();
    final l10n = AppLocalizations.of(context)!;

    return showConfirmActionSheet(
      context,
      title: l10n.profileSignOut,
      message: l10n.profileSignOutConfirm,
      icon: 'assets/images/Icons/logout.svg',
      confirmLabel: l10n.profileSignOut,
      cancelLabel: l10n.profileSignOutCancel,
      actionColor: context.eventColorOr((p) => p.statusDangerFg, fwz: () => context.appColors.danger),
      closeOnConfirm: true,
      onConfirm: vm.signOut,
    );
  }
}
