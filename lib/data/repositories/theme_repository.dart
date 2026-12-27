import 'package:fwz/core/cache/cached_resource.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/data/models/theme/event_theme_model.dart';

class ThemeRepository {
  ThemeRepository._();
  static final ThemeRepository instance = ThemeRepository._();

  static const _theme = CachedResource<EventThemeModel>(
    policy: CachePolicies.eventTheme,
    parse: _parse,
  );

  static EventThemeModel _parse(Map<String, dynamic> body) =>
      EventThemeModel.fromJson(body['data'] as Map<String, dynamic>);

  /// GET /themes/:id (public). Cached inside its fresh window unless
  /// [force].
  Future<EventThemeModel> getTheme(String id, {bool force = false}) =>
      _theme.fetch(ApiEndpoints.themeById(id), force: force);

  /// The saved copy, or null; never the network.
  Future<Cached<EventThemeModel>?> peekTheme(String id) =>
      _theme.peek(ApiEndpoints.themeById(id));

  /// [peekTheme] from memory only (no await).
  Cached<EventThemeModel>? peekThemeSync(String id) =>
      _theme.peekSync(ApiEndpoints.themeById(id));
}
