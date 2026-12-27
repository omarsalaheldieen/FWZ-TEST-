import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Ticket icon on a tinted background, for missing or failed ticket images.
class TicketImagePlaceholder extends StatelessWidget {
  /// Already-scaled icon size (e.g. `40.sp`); not re-scaled here.
  final double iconSize;
  final PhosphorIconData icon;
  final Color? iconColor;

  const TicketImagePlaceholder({
    super.key,
    this.iconSize = 32,
    this.icon = PhosphorIconsRegular.ticket,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = context.eventColorOr(
      (p) => p.bgSurfaceRaised,
      fwz: () => isDark
          ? AppColors.ticketPlaceholderBgDark
          : AppColors.ticketPlaceholderBgLight,
    );
    final fg =
        iconColor ?? (context.eventColorOr((p) => p.textSecondary, fwz: () => isDark ? AppColors.darkSubText : AppColors.lightSubText));

    return Container(
      color: bg,
      child: Center(
        child: PhosphorIcon(icon, size: iconSize, color: fg),
      ),
    );
  }
}
