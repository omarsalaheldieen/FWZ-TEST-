import 'package:fwz/core/cache/cached_resource.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/data/models/settings/app_setting_model.dart';

class SettingsRepository {
  SettingsRepository._();
  static final SettingsRepository instance = SettingsRepository._();

  // Cached (CachePolicies.settings: 5 min without a request), global and
  // per event.
  static const _settings = CachedResource<List<AppSettingModel>>(
    policy: CachePolicies.settings,
    parse: _parse,
  );

  static List<AppSettingModel> _parse(Map<String, dynamic> body) {
    final list = body['data'] as List<dynamic>;
    return list
        .map((e) => AppSettingModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Map<String, dynamic> _query(String? eventId) => {'eventId': ?eventId};

  /// GET /settings (public); with [eventId], event values override global
  /// ones. Cached inside its fresh window unless [force].
  Future<List<AppSettingModel>> getSettings({
    String? eventId,
    bool force = false,
  }) => _settings.fetch(
    ApiEndpoints.settings,
    query: _query(eventId),
    force: force,
  );

  /// The saved copy, or null; never the network.
  Future<Cached<List<AppSettingModel>>?> peekSettings({String? eventId}) =>
      _settings.peek(ApiEndpoints.settings, query: _query(eventId));

  /// [peekSettings] from memory only (no await).
  Cached<List<AppSettingModel>>? peekSettingsSync({String? eventId}) =>
      _settings.peekSync(ApiEndpoints.settings, query: _query(eventId));
}
