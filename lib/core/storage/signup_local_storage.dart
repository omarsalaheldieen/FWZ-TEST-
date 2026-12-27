import 'dart:convert';

import 'package:fwz/core/storage/app_storage.dart';
import 'package:fwz/features/auth/signup/model/signup_model.dart';

class SignUpLocalDataSource {
  static const String _key = 'signup_data';
  static const String _otpCooldownKey = 'otp_cooldown_end_ms';

  Future<void> cacheSignUpData(SignUpModel model) async {
    await AppStorage.prefs.setString(_key, jsonEncode(model.toJson()));
  }

  SignUpModel? getCachedSignUpData() {
    final jsonString = AppStorage.prefs.getString(_key);
    if (jsonString == null) return null;
    return SignUpModel.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
  }

  Future<void> clearCachedData() async {
    await AppStorage.prefs.remove(_key);
    await AppStorage.prefs.remove(_otpCooldownKey);
  }

  Future<void> saveOtpCooldownEnd(int endEpochMs) async {
    await AppStorage.prefs.setInt(_otpCooldownKey, endEpochMs);
  }

  int getRemainingCooldownSeconds() {
    final endMs = AppStorage.prefs.getInt(_otpCooldownKey);
    if (endMs == null) return 0;
    final remaining = (endMs - DateTime.now().millisecondsSinceEpoch) ~/ 1000;
    return remaining > 0 ? remaining : 0;
  }
}
