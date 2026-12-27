import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Saves accepted credentials to the device's password manager and offers
/// saved accounts on sign-in.
abstract final class CredentialAutofill {
  static const _channel = MethodChannel('com.fwz/credentials');

  /// Call after the API accepts the credentials, before leaving the page.
  /// [alreadySaved]: they came unchanged from [pickSaved].
  static Future<void> commit({
    required String? username,
    required String password,
    bool alreadySaved = false,
  }) async {
    if (alreadySaved) {
      TextInput.finishAutofillContext(shouldSave: false);
      return;
    }

    if (defaultTargetPlatform == TargetPlatform.android &&
        username != null &&
        username.isNotEmpty &&
        await _saveWithCredentialManager(username, password)) {
      // Credential Manager handled it; no second prompt from autofill
      TextInput.finishAutofillContext(shouldSave: false);
      return;
    }

    TextInput.finishAutofillContext();
  }

  /// Android: system "Choose a saved password" sheet (none shows when nothing
  /// is saved). Null when closed or unavailable; iOS uses the keyboard.
  static Future<({String username, String password})?> pickSaved() async {
    if (defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      final reply = await _channel.invokeMapMethod<String, String>(
        'getPassword',
      );
      final username = reply?['username'] ?? '';
      final password = reply?['password'] ?? '';
      if (reply?['status'] != 'picked' ||
          username.isEmpty ||
          password.isEmpty) {
        return null;
      }
      return (username: username, password: password);
    } catch (_) {
      // Missing channel or platform error: the user types instead
      return null;
    }
  }

  /// True when the user saved or declined; false when the sheet can't show.
  static Future<bool> _saveWithCredentialManager(
    String username,
    String password,
  ) async {
    try {
      final status = await _channel
          .invokeMethod<String>('savePassword', {
            'username': username,
            'password': password,
          })
          .timeout(const Duration(minutes: 2), onTimeout: () => 'cancelled');
      return status == 'saved' || status == 'cancelled';
    } catch (_) {
      // Missing channel or platform error: autofill saves instead
      return false;
    }
  }
}
