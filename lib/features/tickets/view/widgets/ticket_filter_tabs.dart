import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/tickets/view_model/tickets_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Pinned "By Type / By Day" segmented toggle.
class TicketViewModeToggleDelegate extends SliverPersistentHeaderDelegate {
  final TicketsViewModel vm;
  // Captured as a value: vm is shared, so comparing old.vm.viewMode with
  // vm.viewMode would never see a change
  final TicketViewMode viewMode;
  final bool isDark;

  const TicketViewModeToggleDelegate({
    required this.vm,
    required this.viewMode,
    required this.isDark,
  });

  // 44 tall + 10 padding above and below = 64
  double get _height => (10.h + 44.h + 10.h).ceilToDouble();

  @override
  double get minExtent => _height;
  @override
  double get maxExtent => _height;

  @override
  bool shouldRebuild(TicketViewModeToggleDelegate old) =>
      old.viewMode != viewMode || old.isDark != isDark;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(
      child: _ToggleRow(vm: vm, viewMode: viewMode, isDark: isDark),
    );
  }
}

/// Pill container with the two options.
class _ToggleRow extends StatelessWidget {
  final TicketsViewModel vm;
  final TicketViewMode viewMode;
  final bool isDark;

  const _ToggleRow({
    required this.vm,
    required this.viewMode,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      color: context.eventColors.bgCanvas,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      child: Container(
        height: 44.h,
        decoration: BoxDecoration(
          color: context.eventColors.bgSurface,
          borderRadius: context.eventRadii.lg,
          border: Border.all(
            color: context.eventColors.borderDefault,
            width: 1,
          ),
        ),
        padding: EdgeInsets.all(4.r),
        child: Row(
          children: [
            _ToggleOption(
              label: l10n.ticketsTabByType,
              isSelected: viewMode == TicketViewMode.byType,
              isDark: isDark,
              onTap: () => vm.setViewMode(TicketViewMode.byType),
            ),
            _ToggleOption(
              label: l10n.ticketsTabByDay,
              isSelected: viewMode == TicketViewMode.byDay,
              isDark: isDark,
              onTap: () => vm.setViewMode(TicketViewMode.byDay),
            ),
          ],
        ),
      ),
    );
  }
}

/// One option: primary fill and radius 999 when active, radius 18 when not.
class _ToggleOption extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _ToggleOption({
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.eventColors;
    final activeFill = t.actionPrimaryBg;
    final activeTextColor = t.textOnPrimary;
    final inactiveTextColor = t.textPrimary;

    final borderRadius = context.eventRadii.lg;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: double.infinity,
          decoration: BoxDecoration(
            color: isSelected ? activeFill : Colors.transparent,
            borderRadius: borderRadius,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: context.eventText.style(EventTextKind.labelMd).copyWith(color: isSelected ? activeTextColor : inactiveTextColor),
          ),
        ),
      ),
    );
  }
}
