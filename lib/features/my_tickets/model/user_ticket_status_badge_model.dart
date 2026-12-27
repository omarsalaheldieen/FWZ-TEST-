import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/data/models/ticket/user_ticket_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Badge presentation (label, tone, icon) for a UserTicketStatus. Tone is a
/// role of the open theme; the pill tints it (14% fill, 40% border).
class UserTicketStatusBadgeModel {
  final String label;
  final Color fg;
  final PhosphorIconData icon;

  const UserTicketStatusBadgeModel({
    required this.label,
    required this.fg,
    required this.icon,
  });

  Color get bg => fg.withValues(alpha: 0.14);
  Color get border => fg.withValues(alpha: 0.4);
}

extension UserTicketStatusBadge on UserTicketStatus {
  /// Badge for this status. USED has one label whether the ticket is still
  /// same-day (Active tab) or past (History tab).
  UserTicketStatusBadgeModel badge(AppLocalizations l10n, AppThemeColors c) {
    switch (this) {
      case UserTicketStatus.confirmed:
        return UserTicketStatusBadgeModel(
          label: l10n.myTicketsStatusActive,
          fg: c.success,
          icon: PhosphorIconsBold.checkCircle,
        );
      case UserTicketStatus.used:
        return UserTicketStatusBadgeModel(
          label: l10n.myTicketsStatusUsed,
          fg: c.success,
          icon: PhosphorIconsBold.ticket,
        );
      case UserTicketStatus.expired:
        return UserTicketStatusBadgeModel(
          label: l10n.myTicketsStatusExpired,
          fg: c.danger,
          icon: PhosphorIconsBold.xCircle,
        );
      case UserTicketStatus.cancelled:
        return UserTicketStatusBadgeModel(
          label: l10n.myTicketsStatusCancelled,
          fg: c.danger,
          icon: PhosphorIconsBold.xCircle,
        );
      case UserTicketStatus.refunded:
        return UserTicketStatusBadgeModel(
          label: l10n.myTicketsStatusRefunded,
          fg: c.info,
          icon: PhosphorIconsBold.arrowCounterClockwise,
        );
      case UserTicketStatus.transferredOut:
        // The sender's side of a gift; same pink as the recipient's Gift badge.
        return UserTicketStatusBadgeModel(
          label: l10n.myTicketsStatusTransferred,
          fg: c.brand,
          icon: PhosphorIconsBold.gift,
        );
      case UserTicketStatus.switchedOut:
        // The old ticket of a switch: neutral amber, not an error state.
        return UserTicketStatusBadgeModel(
          label: l10n.myTicketsStatusSwitchedOut,
          fg: c.warning,
          icon: PhosphorIconsBold.arrowsCounterClockwise,
        );
      case UserTicketStatus.unknown:
        return UserTicketStatusBadgeModel(
          label: l10n.myTicketsStatusUnknown,
          fg: c.hint,
          icon: PhosphorIconsBold.circle,
        );
    }
  }
}
