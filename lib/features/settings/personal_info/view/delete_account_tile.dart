import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/sheets/confirm_action_sheet.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/settings/personal_info/delete_account_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Delete account tile; opens the shared ConfirmActionSheet wired to
/// DeleteAccountViewModel (read from Provider).
class DeleteAccountTile extends StatelessWidget {
  final Color iconColor;
  final Color border;

  const DeleteAccountTile({
    super.key,
    required this.iconColor,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final redColor = context.eventColorOr((p) => p.statusDangerFg, fwz: () => AppColors.error);

    return GestureDetector(
      onTap: () => _showSheet(context),
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 12.h, vertical: 12.h),
        decoration: BoxDecoration(
          color: context.eventColorOr((p) => p.bgSurface, fwz: () => theme.colorScheme.secondaryContainer),
          borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 12),
          border: Border.all(color: border, width: 1),
        ),
        child: Row(
          children: [
            PhosphorIcon(PhosphorIconsBold.trash, size: 20, color: redColor),
            SizedBox(width: 4.w),
            Text(
              l10n.deleteAccountTitle,
              style: context.eventText.or(EventTextKind.labelMd, fwz: theme.textTheme.titleMedium?.copyWith(
                color: redColor,
                fontWeight: FontWeight.w400,
              ))?.copyWith(color: redColor),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showSheet(BuildContext context) {
    final vm = context.read<DeleteAccountViewModel>();
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final redColor = context.eventColorOr(
      (p) => p.statusDangerFg,
      fwz: () => isDark ? AppColors.darkRed : AppColors.lightRed,
    );

    return showConfirmActionSheet(
      context,
      title: l10n.deleteAccountTitle,
      message: l10n.deleteAccountConfirm,
      icon: 'assets/images/Icons/delete.svg',
      confirmLabel: l10n.deleteAccountButton,
      cancelLabel: l10n.deleteAccountCancel,
      actionColor: redColor,
      onConfirm: () => vm.confirmDelete(context),
    );
  }
}
