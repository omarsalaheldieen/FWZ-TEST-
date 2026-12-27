import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/app/providers/score_provider.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/utils/app_l10n.dart';
import 'package:fwz/features/home/model/home_model.dart';
import 'package:material_ui/material_ui.dart';

/// Home shell state: current tab, visited tabs, and the top-bar user model.
class HomeViewModel extends ChangeNotifier {
  final AppStateProvider _appState;
  final UserProvider _userProvider;
  final ScoreProvider _scoreProvider = ScoreProvider.instance;

  HomeTab _currentTab = HomeTab.home;
  HomeTab get currentTab => _currentTab;

  // Tabs build on first visit, so unvisited tabs (e.g. Prizes) never fetch.
  final Set<HomeTab> _visitedTabs = {HomeTab.home};
  bool hasVisited(HomeTab tab) => _visitedTabs.contains(tab);

  HomeViewModel({
    required AppStateProvider appState,
    required UserProvider userProvider,
  }) : _appState = appState,
       _userProvider = userProvider {
    // Rebuild the top bar's rank/points on score.updated.
    _scoreProvider.addListener(_onScoreChanged);
  }

  void _onScoreChanged() => notifyListeners();

  HomeModel get homeModel {
    final user = _userProvider.user;
    return HomeModel(
      displayName: user?.displayName ?? user?.username ?? appL10n().commonGuest,
      username: user?.username ?? '',
      qrCode: user?.qrCode ?? '',
      globalRank: _scoreProvider.hasScore ? '${_scoreProvider.rank}' : '—',
      points: _scoreProvider.hasScore ? '${_scoreProvider.points}' : '—',
    );
  }

  void selectTab(HomeTab tab) {
    if (tab == HomeTab.qr) return; // QR button handled separately
    final comingFromAnotherTab = _currentTab != HomeTab.profile;
    _currentTab = tab;
    _visitedTabs.add(tab);
    notifyListeners();

    // Log tab switch (always, regardless of which tab was active before)
    AnalyticsService.logTabSwitched(tab: _tabName(tab));

    // Only refresh the More page when navigating TO it from a different tab.
    if (tab == HomeTab.profile && comingFromAnotherTab) {
      onMoreTabSelected?.call();
    }
  }

  /// Back to the event tab after sign-out if the open tab has no guest
  /// view (Queue and More show their own guest states, Prizes is public).
  void resetToEventTab() {
    if (_currentTab == HomeTab.home ||
        _currentTab == HomeTab.map ||
        _currentTab == HomeTab.quests ||
        _currentTab == HomeTab.profile) {
      return;
    }
    _currentTab = HomeTab.home;
    notifyListeners();
  }

  String _tabName(HomeTab tab) {
    switch (tab) {
      case HomeTab.home:
        return 'home';
      case HomeTab.map:
        return 'map';
      case HomeTab.quests:
        return 'quests';
      case HomeTab.profile:
        return 'profile';
      case HomeTab.qr:
        return 'qr';
    }
  }

  /// Set by the More tab page so selecting the tab refreshes it.
  VoidCallback? onMoreTabSelected;

  Future<void> onLogout() async {
    await _appState.signOut();
  }

  void logQrOpened() {
    AnalyticsService.logQrOpened();
  }

  @override
  void dispose() {
    _scoreProvider.removeListener(_onScoreChanged);
    super.dispose();
  }
}
