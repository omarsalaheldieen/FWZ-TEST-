import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/app/providers/locale_provider.dart';
import 'package:fwz/core/app/providers/score_provider.dart';
import 'package:fwz/core/app/providers/theme_provider.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/utils/app_l10n.dart';
import 'package:fwz/data/repositories/profile_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Profile tab state: user, rank, theme and language toggles, refresh and
/// sign-out.
class ProfileViewModel extends ChangeNotifier {
  final AppStateProvider _appState;
  final UserProvider _userProvider;
  final ThemeProvider _themeProvider;
  final LocaleProvider _localeProvider;
  final ProfileRepository _profileController;
  final ScoreProvider _scoreProvider = ScoreProvider.instance;

  ProfileViewModel({
    required AppStateProvider appState,
    required UserProvider userProvider,
    required ThemeProvider themeProvider,
    required LocaleProvider localeProvider,
  }) : _appState = appState,
       _userProvider = userProvider,
       _themeProvider = themeProvider,
       _localeProvider = localeProvider,
       _profileController = ProfileRepository.instance {
    // Forward UserProvider changes so the header re-renders when
    // displayName (or any user field) is updated from PersonalInfoPage.
    _userProvider.addListener(_onUserChanged);
    // Forward ScoreProvider changes so the rank display re-renders live
    // on `score.updated`.
    _scoreProvider.addListener(_onUserChanged);
    _loadAppVersion();
  }

  // App version
  String _appVersion = '';
  String get appVersion => _appVersion.isNotEmpty ? 'V.$_appVersion' : '';

  Future<void> _loadAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      _appVersion = info.version;
      notifyListeners();
    } catch (_) {
      // Fails on hot restart after adding the plugin; badge stays hidden.
    }
  }

  // User data
  String? get avatarUrl => _userProvider.user?.avatar;

  void _onUserChanged() => notifyListeners();

  @override
  void dispose() {
    _userProvider.removeListener(_onUserChanged);
    _scoreProvider.removeListener(_onUserChanged);
    super.dispose();
  }

  String get displayName =>
      _userProvider.user?.displayName ??
      _userProvider.user?.username ??
      appL10n().commonGuest;

  String get username => _userProvider.user?.username ?? '';
  String get email => _userProvider.user?.email ?? '';
  int get completionPercent => 25;
  String get globalRank =>
      _scoreProvider.hasScore ? '${_scoreProvider.rank}' : '—';
  String get points =>
      _scoreProvider.hasScore ? '${_scoreProvider.points}' : '—';

  // Theme
  bool get isDarkMode => _themeProvider.themeMode == ThemeMode.dark;

  Future<void> toggleTheme() async {
    await _themeProvider.toggleDarkLight();
  }

  // Language
  bool get isEnglish => _localeProvider.locale.languageCode == 'en';

  String get currentLangLabel =>
      _localeProvider.locale.languageCode == 'en' ? 'English' : 'عربي';

  /// Toggles the locale, then opens the language splash, which reloads data in
  /// the new language and returns to Home.
  Future<void> toggleLanguage(BuildContext context) async {
    await _localeProvider.toggleLocale();
    // The PATCH /me language sync runs first on the splash page.
    if (!context.mounted) return;
    context.go(AppRoutes.languageSplash);
  }

  // Refresh state
  bool _isRefreshing = false;
  bool get isRefreshing => _isRefreshing;

  /// Refetches the profile on every tab tap; the header shimmers meanwhile.
  Future<void> refresh() async {
    // Guests see the guest More view; there is no profile to fetch.
    if (!_appState.isAuthenticated) return;
    _isRefreshing = true;
    notifyListeners();
    try {
      final user = await _profileController.getProfile();
      _userProvider.setUser(user);
    } catch (_) {
      // Silently ignore — stale cached data remains displayed.
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  /// POST /auth/logout (the repository clears tokens), then the app signs out.
  Future<void> signOut() async {
    await _profileController.logout();
    await _appState.signOut();
  }
}
