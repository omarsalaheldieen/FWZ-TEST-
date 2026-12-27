import 'package:fwz/common/layout/fwz_bottom_nav_bar.dart';
import 'package:fwz/features/events_home/model/events_home_tab.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Events home bottom nav: Home and More. Same bar as the event page, with
/// only the platform-level tabs and no QR button.
class EventsHomeBottomBar extends StatelessWidget {
  final EventsHomeTab currentTab;
  final ValueChanged<EventsHomeTab> onSelect;

  const EventsHomeBottomBar({
    super.key,
    required this.currentTab,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FwzBottomNavBar(
      items: [
        FwzBottomNavItem(
          icon: PhosphorIconsBold.house,
          label: l10n.navHome,
          isActive: currentTab == EventsHomeTab.home,
          onTap: () => onSelect(EventsHomeTab.home),
        ),
        FwzBottomNavItem(
          icon: PhosphorIconsBold.list,
          label: l10n.navMore,
          isActive: currentTab == EventsHomeTab.more,
          onTap: () => onSelect(EventsHomeTab.more),
        ),
      ],
    );
  }
}
