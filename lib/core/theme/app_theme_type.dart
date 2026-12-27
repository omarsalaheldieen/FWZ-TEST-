import 'package:fwz/data/models/theme/event_theme_model.dart';
import 'package:material_ui/material_ui.dart';

export 'package:fwz/data/models/theme/event_theme_model.dart'
    show EventThemeModel;

/// The app's two kinds of theme, each in light and dark.
enum AppThemeType {
  /// FWZ platform: events home, its More tab and QR, auth flows, staff.
  fwz,

  /// An event's theme from the backend: the event page and everything
  /// opened from it.
  event,
}

/// The theme of a screen: FWZ, or one event's backend theme.
@immutable
class AppThemeChoice {
  const AppThemeChoice.fwz() : eventTheme = null;

  const AppThemeChoice.event(EventThemeModel this.eventTheme);

  /// Null for FWZ.
  final EventThemeModel? eventTheme;

  AppThemeType get type =>
      eventTheme == null ? AppThemeType.fwz : AppThemeType.event;

  bool get isFwz => eventTheme == null;

  /// The brightness the event theme forces (its `mode` is DARK or LIGHT);
  /// null when the user's light / dark setting applies.
  Brightness? get fixedBrightness => eventTheme?.fixedBrightness;

  /// Identity for theme caches.
  String get key => eventTheme == null ? 'fwz' : 'event/${eventTheme!.key}';

  @override
  bool operator ==(Object other) => other is AppThemeChoice && other.key == key;

  @override
  int get hashCode => key.hashCode;
}
