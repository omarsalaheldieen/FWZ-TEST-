import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/my_tickets/view_model/my_tickets_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Active / History toggle; the selected tab is filled with the accent.
class MyTicketsTabToggle extends StatelessWidget {
  final MyTicketsTab selected;
  final ValueChanged<MyTicketsTab> onTabSelected;

  const MyTicketsTabToggle({
    super.key,
    required this.selected,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      height: 46.h,
      decoration: BoxDecoration(
        color: context.eventColorOr((p) => p.bgSurface, fwz: () => c.panel),
        borderRadius: context.eventRadii.or(EventRadiusToken.lg, fwz: 12),
        border: Border.all(color: context.eventColorOr((p) => p.borderDefault, fwz: () => c.panelBorder)),
      ),
      padding: EdgeInsets.all(3.r),
      child: Row(
        children: [
          _TabButton(
            label: l10n.myTicketsActiveTab,
            isSelected: selected == MyTicketsTab.active,
            onTap: () => onTabSelected(MyTicketsTab.active),
          ),
          SizedBox(width: 6.w),
          _TabButton(
            label: l10n.myTicketsHistoryTab,
            isSelected: selected == MyTicketsTab.history,
            onTap: () => onTabSelected(MyTicketsTab.history),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.appColors;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          height: double.infinity,
          decoration: BoxDecoration(
            color: isSelected ? context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => c.accent) : Colors.transparent,
            borderRadius: context.eventRadii.or(EventRadiusToken.lg, fwz: 10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: context.eventText.or(EventTextKind.labelLg, fwz: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
              height: 1,
              color: isSelected ? context.eventColorOr((p) => p.textOnPrimary, fwz: () => c.onAccent) : context.eventColorOr((p) => p.textSecondary, fwz: () => c.inkMuted),
            ))?.copyWith(color: isSelected ? context.eventColorOr((p) => p.textOnPrimary, fwz: () => c.onAccent) : context.eventColorOr((p) => p.textSecondary, fwz: () => c.inkMuted)),
          ),
        ),
      ),
    );
  }
}
