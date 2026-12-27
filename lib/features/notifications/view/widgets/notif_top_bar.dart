import 'package:fwz/common/layout/app_page_header.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Back button with the "Mark all read" pill, then the "Notifications" title.
class NotifTopBar extends StatelessWidget {
  const NotifTopBar({
    super.key,
    required this.onMarkAllRead,
    required this.isMarkingAll,
    required this.hasUnread,
  });

  final VoidCallback onMarkAllRead;
  final bool isMarkingAll;
  final bool hasUnread;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppPageHeader(
      title: l10n.notificationsTitle,
      trailing: AppHeaderPill(
        label: l10n.notificationsMarkAllRead,
        icon: PhosphorIconsBold.check,
        isLoading: isMarkingAll,
        onTap: hasUnread || isMarkingAll ? onMarkAllRead : null,
      ),
    );
  }
}
