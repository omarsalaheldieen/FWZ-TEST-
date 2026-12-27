import 'package:fwz/common/layout/fwz_bottom_nav_bar.dart';
import 'package:fwz/core/app/providers/participation_provider.dart';
import 'package:fwz/core/routing/auth_gate.dart';
import 'package:fwz/features/home/model/home_model.dart';
import 'package:fwz/features/home/view_model/home_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Event page bottom nav: Home, Queue, (QR slot), Prizes and More. The Queue
/// tab pulses red while the user is called up in an activation.
class HomeBottomBar extends StatelessWidget {
  const HomeBottomBar({super.key});

  // Guests may open every tab; Queue and More show their guest views.
  static const _publicTabs = {
    HomeTab.home,
    HomeTab.map,
    HomeTab.quests,
    HomeTab.profile,
  };

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final hasCalled = context.select<ParticipationProvider, bool>(
      (p) => p.hasCalled,
    );
    final l10n = AppLocalizations.of(context)!;

    Widget item(
      HomeTab tab,
      IconData icon,
      String label, {
      bool isAlert = false,
    }) {
      return FwzBottomNavItem(
        icon: icon,
        label: label,
        isActive: vm.currentTab == tab,
        isAlert: isAlert,
        onTap: () {
          if (!_publicTabs.contains(tab) && !AuthGate.ensure(context)) return;
          vm.selectTab(tab);
        },
      );
    }

    return FwzBottomNavBar(
      items: [
        item(HomeTab.home, PhosphorIconsBold.house, l10n.navHome),
        item(
          HomeTab.map,
          PhosphorIconsBold.usersFour,
          l10n.navQueue,
          isAlert: hasCalled,
        ),
        FwzBottomNavBar.fabGap,
        item(HomeTab.quests, PhosphorIconsBold.gift, l10n.navPrizes),
        item(HomeTab.profile, PhosphorIconsBold.list, l10n.navMore),
      ],
    );
  }
}
