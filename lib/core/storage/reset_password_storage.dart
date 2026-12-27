import 'package:fwz/core/storage/app_storage.dart';

class ResetPasswordStorage {
  static const _keyIdentifier = 'reset_identifier';
  static const _keyChannel = 'reset_channel';

  static Future<void> save({
    required String identifier,
    required String channel,
  }) async {
    await AppStorage.prefs.setString(_keyIdentifier, identifier);
    await AppStorage.prefs.setString(_keyChannel, channel);
  }

  static String? getIdentifier() => AppStorage.prefs.getString(_keyIdentifier);

  static String? getChannel() => AppStorage.prefs.getString(_keyChannel);

  static Future<void> clear() async {
    await AppStorage.prefs.remove(_keyIdentifier);
    await AppStorage.prefs.remove(_keyChannel);
  }
}
