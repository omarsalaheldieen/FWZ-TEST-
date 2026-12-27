import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/features/onboarding/model/onboarding_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class OnboardingViewModel extends ChangeNotifier {
  final AppStateProvider _appState;
  final PageController pageController = PageController();

  int currentIndex = 0;

  OnboardingViewModel(this._appState);

  List<OnboardingPageModel> getPages(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return [
      OnboardingPageModel(
        title: l10n.onboardingTitle1,
        description: l10n.onboardingDesc1,
        imagePath: 'assets/images/onboarding/1.png',
      ),
      OnboardingPageModel(
        title: l10n.onboardingTitle2,
        description: l10n.onboardingDesc2,
        imagePath: 'assets/images/onboarding/2.png',
      ),
      OnboardingPageModel(
        title: l10n.onboardingTitle3,
        description: l10n.onboardingDesc3,
        imagePath: 'assets/images/onboarding/3.png',
      ),
    ];
  }

  bool isFirst(int length) => currentIndex == 0;
  bool isLast(int length) => currentIndex == length - 1;

  void onPageChanged(int index) {
    currentIndex = index;
    notifyListeners();
  }

  void nextPage(int length) {
    if (!isLast(length)) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  void skip(int length) {
    // Log which page the user skipped from
    AnalyticsService.logOnboardingSkipped(atPage: currentIndex);
    pageController.jumpToPage(length - 1);
  }

  /// Called from the last slide's button, before opening the events home.
  Future<void> complete() async {
    await AnalyticsService.logOnboardingCompleted();
    await _appState.completeOnboarding();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
}
