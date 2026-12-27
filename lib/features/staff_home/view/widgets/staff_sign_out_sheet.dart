import 'package:fwz/common/sheets/confirm_action_sheet.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/features/staff_home/view_model/staff_home_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Staff sign-out confirmation (StaffTopBar). Same sheet and copy as
/// ProfileSignOutTile, which reads MoreViewModel and so can't be reused here.
Future<void> showStaffSignOutSheet(BuildContext context) {
  final vm = context.read<StaffHomeViewModel>();
  final l10n = AppLocalizations.of(context)!;

  return showConfirmActionSheet(
    context,
    title: l10n.profileSignOut,
    message: l10n.profileSignOutConfirm,
    icon: 'assets/images/Icons/logout.svg',
    confirmLabel: l10n.profileSignOut,
    cancelLabel: l10n.profileSignOutCancel,
    actionColor: context.appColors.danger,
    closeOnConfirm: true,
    onConfirm: vm.onLogout,
  );
}
