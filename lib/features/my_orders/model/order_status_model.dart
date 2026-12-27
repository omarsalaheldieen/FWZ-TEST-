import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

// Badge config (OrderStatusBadge)
class OrderStatusBadgeModel {
  final String label;

  /// Text/icon colour; the pill is this at 16% fill and 40% border.
  final Color tone;
  final PhosphorIconData icon;

  const OrderStatusBadgeModel({
    required this.label,
    required this.tone,
    required this.icon,
  });
}

// Text config ("Payment status" row)
class OrderStatusTextModel {
  final String label;
  final Color color;

  const OrderStatusTextModel({required this.label, required this.color});
}

// Resolver
/// Order status to UI: success, pending or negative, coloured with the
/// open theme's roles.
abstract final class OrderStatusModel {
  OrderStatusModel._();

  static OrderStatusBadgeModel badge(BuildContext context, String status) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    switch (status) {
      case 'FULFILLED':
      case 'PAID':
        return OrderStatusBadgeModel(
          label: l10n.orderStatusSuccess,
          tone: context.eventColorOr((p) => p.statusSuccessFg, fwz: () => c.success),
          icon: PhosphorIconsBold.checkCircle,
        );
      case 'PENDING':
      case 'AWAITING_PAYMENT':
        return OrderStatusBadgeModel(
          label: l10n.orderStatusPending,
          tone: context.eventColorOr((p) => p.statusWarningFg, fwz: () => c.warning),
          icon: PhosphorIconsBold.clock,
        );
      case 'PAYMENT_FAILED':
        return OrderStatusBadgeModel(
          label: l10n.orderStatusFailed,
          tone: context.eventColorOr((p) => p.statusDangerFg, fwz: () => c.danger),
          icon: PhosphorIconsBold.xCircle,
        );
      case 'CANCELLED':
        return OrderStatusBadgeModel(
          label: l10n.orderStatusCancelled,
          tone: context.eventColorOr((p) => p.statusDangerFg, fwz: () => c.danger),
          icon: PhosphorIconsBold.xCircle,
        );
      case 'EXPIRED':
        return OrderStatusBadgeModel(
          label: l10n.orderStatusExpired,
          tone: context.eventColorOr((p) => p.statusDangerFg, fwz: () => c.danger),
          icon: PhosphorIconsBold.xCircle,
        );
      default:
        return OrderStatusBadgeModel(
          label: status,
          tone: context.eventColorOr((p) => p.textTertiary, fwz: () => c.hint),
          icon: PhosphorIconsBold.circle,
        );
    }
  }

  /// Label + colour for the "Payment status" row.
  static OrderStatusTextModel text(BuildContext context, String status) {
    final b = badge(context, status);
    return OrderStatusTextModel(label: b.label, color: b.tone);
  }
}
