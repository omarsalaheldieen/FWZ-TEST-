import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/app/providers/cart_provider.dart';
import 'package:fwz/core/app/providers/event_provider.dart';
import 'package:fwz/core/app/providers/event_themes_provider.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_controller.dart';
import 'package:fwz/core/theme/app_theme_scope.dart';
import 'package:fwz/features/home/model/home_model.dart';
import 'package:fwz/features/home/view/pages/home_content/home_content_page.dart';
import 'package:fwz/features/home/view/pages/profile/profile_page.dart';
import 'package:fwz/features/home/view/widgets/home_bottom_bar.dart';
import 'package:fwz/features/home/view/widgets/home_qr_fab.dart';
import 'package:fwz/features/home/view/widgets/home_top_bar.dart';
import 'package:fwz/features/home/view_model/home_view_model.dart';
import 'package:fwz/features/my_queues/view/my_queues_page.dart';
import 'package:fwz/features/prizes/view/prizes_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Event page shell: event, My Queues, Prizes and More tabs plus the QR
/// FAB. Guests get no My Queues tab and a locked QR sheet.
class HomePage extends StatelessWidget {
  /// Event id or slug from the route.
  final String eventKey;

  const HomePage({super.key, required this.eventKey});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<HomeViewModel>(
      create: (context) => HomeViewModel(
        appState: context.read<AppStateProvider>(),
        userProvider: context.read<UserProvider>(),
      ),
      // Theme from the route key: the provider can hold the previous event
      // on the first frame. Rebuilds when the event's theme loads.
      child: ListenableBuilder(
        listenable: EventThemesProvider.instance,
        builder: (context, _) {
          context.watch<EventProvider>();
          return AppThemeScope(
            theme: AppThemeController.themeForEventKey(eventKey),
            child: _HomeView(eventKey: eventKey),
          );
        },
      ),
    );
  }
}

class _HomeView extends StatefulWidget {
  final String eventKey;

  const _HomeView({required this.eventKey});

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  bool _signedInExtrasStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      EventProvider.instance.select(widget.eventKey);
    });
  }

  /// Cart badge, once per signed-in visit (also after a guest logs in on
  /// this page). Banners are public and load with the event content.
  void _startSignedInExtras() {
    _signedInExtrasStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CartProvider>().load();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Re-runs whenever the auth state notifies.
    final signedIn = Provider.of<AppStateProvider>(context).isAuthenticated;
    if (signedIn && !_signedInExtrasStarted) _startSignedInExtras();
    if (!signedIn) {
      _signedInExtrasStarted = false;
      // Tabs without a guest view go back to the event tab.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<HomeViewModel>().resetToEventTab();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    // HomeTab.qr is the FAB, not a page: later tab indices shift by one.
    final tabIndex = vm.currentTab.index > HomeTab.qr.index
        ? vm.currentTab.index - 1
        : vm.currentTab.index;

    final tabs = <Widget>[
      // Home tab (with the top bar); always built as the first tab.
      Column(
        children: [
          HomeTopBar(model: vm.homeModel),
          const Expanded(child: HomeContentPage()),
        ],
      ),
      // Other tabs build on first visit and then stay alive, so
      // e.g. GET /prizes never fires until Prizes is opened.
      vm.hasVisited(HomeTab.map)
          ? const MyQueuesPage()
          : const SizedBox.shrink(),
      vm.hasVisited(HomeTab.quests)
          ? const PrizesPage()
          : const SizedBox.shrink(),
      vm.hasVisited(HomeTab.profile)
          ? ProfilePage(
              bindRefresh: (refresh) => vm.onMoreTabSelected = refresh,
            )
          : const SizedBox.shrink(),
    ];

    return Scaffold(
      backgroundColor: context.eventColors.bgCanvas,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: tabIndex,
          // Hidden tabs keep their state; TickerMode stops their animations
          // (IndexedStack alone keeps them running off screen).
          children: [
            for (var i = 0; i < tabs.length; i++)
              TickerMode(enabled: i == tabIndex, child: tabs[i]),
          ],
        ),
      ),
      bottomNavigationBar: const HomeBottomBar(),
      floatingActionButton: HomeQrFab(
        model: () => vm.homeModel,
        onOpened: vm.logQrOpened,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}
