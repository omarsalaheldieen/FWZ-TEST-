import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/routing/event_location.dart';
import 'package:fwz/data/models/user/user_model.dart';
import 'package:go_router/go_router.dart';

/// Leaves the auth flow after a sign-in and lands where the guest was
/// (the redirect only sees the page login was pushed over).
abstract final class PostAuthNavigator {
  /// Set by createRouter.
  static GoRouter? router;

  static void afterSignIn(AppStateProvider appState) {
    final r = router;
    if (r == null) return;

    final isStaff = appState.userProvider.user?.isStaff ?? false;
    final target = appState.postAuthLocation;
    appState.setPostAuthLocation(null);

    if (isStaff) {
      r.go(AppRoutes.staffHome);
      return;
    }
    if (target == null || target.startsWith(AppRoutes.home)) {
      // Home and event pages rebuild their own back stack (sub-routes).
      r.go(target ?? AppRoutes.home);
      return;
    }
    // A pushed screen (tickets, quests…): restore it over its event page so
    // back still works.
    r.go(currentEventLocation());
    r.push(target);
  }
}
