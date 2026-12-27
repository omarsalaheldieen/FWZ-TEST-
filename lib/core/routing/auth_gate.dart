import 'dart:async';

import 'package:fwz/common/sheets/login_required_sheet.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/network/session_restore_gate.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Guest access control for actions that need an account.
abstract final class AuthGate {
  static bool isGuest(BuildContext context) =>
      !context.read<AppStateProvider>().isAuthenticated;

  /// True when signed in; otherwise shows the login prompt and returns false.
  /// During the launch session check: false, prompt only if it ends signed out.
  static bool ensure(BuildContext context, {String? returnTo}) {
    final appState = context.read<AppStateProvider>();
    if (appState.isAuthenticated) return true;
    final location = returnTo ?? currentLocation(context);
    void prompt() => LoginRequiredSheet.show(context, returnTo: location);
    if (appState.isRestoringSession) {
      _afterCheck(context, appState, onGuest: prompt);
    } else {
      prompt();
    }
    return false;
  }

  /// Runs [action] only for signed-in users (after the launch session check
  /// when it is still running).
  static void guard(
    BuildContext context,
    VoidCallback action, {
    String? returnTo,
  }) {
    final appState = context.read<AppStateProvider>();
    if (appState.isAuthenticated) return action();
    final location = returnTo ?? currentLocation(context);
    void prompt() => LoginRequiredSheet.show(context, returnTo: location);
    if (appState.isRestoringSession) {
      _afterCheck(context, appState, onSignedIn: action, onGuest: prompt);
    } else {
      prompt();
    }
  }

  /// [signedIn] or [guest] by session, waiting out the launch session check.
  static void resolve(
    BuildContext context, {
    required VoidCallback signedIn,
    required VoidCallback guest,
  }) {
    final appState = context.read<AppStateProvider>();
    if (appState.isAuthenticated) return signedIn();
    if (!appState.isRestoringSession) return guest();
    _afterCheck(context, appState, onSignedIn: signedIn, onGuest: guest);
  }

  /// Runs the callback matching the result of the in-flight session check;
  /// nothing when the session is parked (offline) or still unconfirmed.
  static void _afterCheck(
    BuildContext context,
    AppStateProvider appState, {
    VoidCallback? onSignedIn,
    required VoidCallback onGuest,
  }) {
    if (!appState.isCheckingSession) return;
    unawaited(
      SessionRestoreGate.wait().then((_) {
        if (!context.mounted) return;
        if (appState.isAuthenticated) {
          onSignedIn?.call();
        } else if (appState.status == AppStatus.unauthenticated) {
          onGuest();
        }
      }),
    );
  }

  /// Location of the page [context] belongs to (a pushed screen included),
  /// used as the post-login destination.
  static String currentLocation(BuildContext context) {
    try {
      return GoRouterState.of(context).uri.toString();
    } catch (_) {
      // Outside a page (e.g. a root-navigator sheet): the base location.
      return GoRouter.of(
        context,
      ).routerDelegate.currentConfiguration.uri.toString();
    }
  }

  /// Opens login on top of the current stack; after sign-in the router
  /// lands on [returnTo].
  static void openLogin(BuildContext context, {String? returnTo}) =>
      _open(context, AppRoutes.login, returnTo);

  static void openSignup(BuildContext context, {String? returnTo}) =>
      _open(context, AppRoutes.signup, returnTo);

  static void _open(BuildContext context, String route, String? returnTo) {
    context.read<AppStateProvider>().setPostAuthLocation(
      returnTo ?? currentLocation(context),
    );
    context.push(route);
  }

  /// Leaves the auth flow without signing in.
  static void closeAuthFlow(BuildContext context) {
    context.read<AppStateProvider>().setPostAuthLocation(null);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }
}
