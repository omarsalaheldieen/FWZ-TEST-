import 'dart:convert';

import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/cache/cache_policy.dart';
import 'package:fwz/core/storage/app_storage.dart';
import 'package:fwz/data/models/user/user_model.dart';

class UserStorage {
  static const _keyUser = 'cached_user';

  static Future<void> saveUser(UserModel user) async {
    await AppStorage.prefs.setString(_keyUser, jsonEncode(user.toJson()));
    await _followAccount(user.id);
  }

  /// Keeps the API cache's account in step with the stored user; switching
  /// accounts drops the previous account's saved responses.
  static Future<void> _followAccount(String id) async {
    final cache = ApiCache.instance;
    final previous = cache.account;
    if (previous == id) return;
    if (previous != null) await cache.clearScope(CacheScope.account);
    cache.setAccount(id);
  }

  static UserModel? getUser() {
    final raw = AppStorage.prefs.getString(_keyUser);
    if (raw == null) return null;
    try {
      return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearUser() async {
    await AppStorage.prefs.remove(_keyUser);
    ApiCache.instance.setAccount(null);
  }
}
