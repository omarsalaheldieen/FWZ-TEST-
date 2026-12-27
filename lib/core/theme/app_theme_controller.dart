import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:fwz/core/app/providers/event_themes_provider.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/app_theme_type.dart';
import 'package:fwz/data/models/event/event_model.dart';
import 'package:go_router/go_router.dart';

/// Finds a loaded event by id or slug (the events list).
typedef EventLookup = EventModel? Function(String idOrSlug);

/// The MaterialApp theme, derived from the navigation stack: FWZ, the
/// event's backend theme, or the theme of the screen below.
class AppThemeController extends ValueNotifier<AppThemeChoice> {
  AppThemeController._() : super(platformTheme);
  static final AppThemeController instance = AppThemeController._();

  /// Theme of the platform shell (events home, auth, staff).
  static const platformTheme = AppThemeChoice.fwz();

  static EventLookup? _eventLookup;

  /// Theme of [event]: its `themeId` theme once loaded, else the fallback
  /// (no `themeId`, or still loading).
  static AppThemeChoice themeForEvent(EventModel? event) =>
      AppThemeChoice.event(
        EventThemesProvider.instance.themeFor(event?.themeId),
      );

  /// Theme of the event a route points at ([key] = slug or id); the
  /// fallback until the event is in the list.
  static AppThemeChoice themeForEventKey(String? key) {
    if (key == null || key.isEmpty) return themeForEvent(null);
    return themeForEvent(_eventLookup?.call(key));
  }

  GoRouter? _router;
  Listenable? _events;
  final Listenable _themes = EventThemesProvider.instance;
  bool _themesAttached = false;

  /// Re-resolves the theme on every navigation of [router], when [events]
  /// notifies and when a theme loads. [eventLookup] finds an event by id or
  /// slug.
  void attach(GoRouter router, {EventLookup? eventLookup, Listenable? events}) {
    _eventLookup = eventLookup ?? _eventLookup;
    if (!identical(_events, events)) {
      _events?.removeListener(_sync);
      _events = events?..addListener(_sync);
    }
    if (!_themesAttached) {
      _themes.addListener(_sync);
      _themesAttached = true;
    }
    if (identical(_router, router)) return;
    _router?.routerDelegate.removeListener(_sync);
    _router = router..routerDelegate.addListener(_sync);
    _sync();
  }

  void detach() {
    _router?.routerDelegate.removeListener(_sync);
    _router = null;
    _events?.removeListener(_sync);
    _events = null;
    if (_themesAttached) {
      _themes.removeListener(_sync);
      _themesAttached = false;
    }
  }

  void _sync() {
    final router = _router;
    if (router == null) return;
    final next = resolve(
      locationsOf(router.routerDelegate.currentConfiguration),
    );
    if (next == value) return;
    // Navigation can notify mid-build (redirects); never rebuild the app
    // root from inside a build.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => value = next);
    } else {
      value = next;
    }
  }

  // Resolution (pure, unit-tested)
  /// Theme for a stack of locations, bottom → top: the top-most location
  /// that defines a theme wins; [platformTheme] if none does.
  @visibleForTesting
  static AppThemeChoice resolve(List<String> locations) {
    for (final location in locations.reversed) {
      final theme = themeOfLocation(location);
      if (theme != null) return theme;
    }
    return platformTheme;
  }

  /// Theme a single location defines, or null if it inherits.
  @visibleForTesting
  static AppThemeChoice? themeOfLocation(String location) {
    final path = Uri.tryParse(location)?.path ?? location;
    if (path.startsWith(AppRoutes.eventPrefix)) {
      return themeForEventKey(eventKeyOf(path));
    }
    if (path == AppRoutes.home || _matches(path, _platformPaths)) {
      return platformTheme;
    }
    return null;
  }

  /// The `:idOrSlug` segment of an event [path], decoded; null if absent.
  @visibleForTesting
  static String? eventKeyOf(String path) {
    final rest = path.substring(AppRoutes.eventPrefix.length);
    final segment = rest.split('/').first;
    if (segment.isEmpty) return null;
    try {
      return Uri.decodeComponent(segment);
    } on ArgumentError {
      return segment;
    }
  }

  static bool _matches(String path, List<String> prefixes) =>
      prefixes.any((prefix) => path == prefix || path.startsWith('$prefix/'));

  /// Auth flows and platform-level screens.
  static const _platformPaths = [
    AppRoutes.onboarding,
    AppRoutes.languageSplash,
    AppRoutes.login,
    AppRoutes.signup,
    AppRoutes.selectVerification,
    AppRoutes.verificationCode,
    AppRoutes.createPassword,
    AppRoutes.requestResetPassword, // + /verify-otp, /new-password
    AppRoutes.reauth,
    AppRoutes.forceUpdate,
    // Staff tools (select event, staff home, scanners, desks)
    '/staff',
  ];

  /// Matched locations of [config], bottom → top, including pushed screens
  /// and screens inside shell routes.
  static List<String> locationsOf(RouteMatchList config) {
    final out = <String>[];
    void walk(List<RouteMatchBase> matches) {
      for (final match in matches) {
        if (match is ImperativeRouteMatch) {
          walk(match.matches.matches);
        } else if (match is ShellRouteMatch) {
          walk(match.matches);
        } else {
          out.add(match.matchedLocation);
        }
      }
    }

    walk(config.matches);
    if (out.isEmpty) out.add(config.uri.path);
    return out;
  }
}
