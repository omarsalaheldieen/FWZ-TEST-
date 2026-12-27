import 'dart:typed_data';

import 'package:fwz/core/storage/user_storage.dart';
import 'package:fwz/data/models/user/user_model.dart';
import 'package:material_ui/material_ui.dart';

class UserProvider extends ChangeNotifier {
  UserModel? _user;

  // Cropped avatar bytes, shown locally while the upload is in flight.
  Uint8List? _pendingAvatarBytes;

  UserModel? get user => _user;
  bool get isLoaded => _user != null;

  /// Non-null while an avatar upload is in-flight.
  /// Widgets should prefer this over the network URL during that window.
  Uint8List? get pendingAvatarBytes => _pendingAvatarBytes;

  /// Load persisted user from SharedPreferences into memory.
  Future<void> loadFromStorage() async {
    // Synchronous: AppStorage.prefs is already initialized.
    _user = UserStorage.getUser();
    // No notifyListeners here — called during init before tree is built
  }

  /// Save a new user both in memory and SharedPreferences.
  Future<void> setUser(UserModel user) async {
    _user = user;
    await UserStorage.saveUser(user);
    notifyListeners();
  }

  /// Called right after crop, before upload starts.
  /// Triggers a rebuild so all avatar widgets show the local image immediately.
  void setPendingAvatarBytes(Uint8List bytes) {
    _pendingAvatarBytes = bytes;
    notifyListeners();
  }

  /// Called when upload completes (success or error).
  void clearPendingAvatarBytes() {
    _pendingAvatarBytes = null;
    notifyListeners();
  }

  /// Called after removing the avatar — nulls the avatar URL in memory
  /// and in SharedPreferences so all widgets show the fallback icon.
  Future<void> clearAvatar() async {
    if (_user == null) return;
    _user = _user!.copyWith(avatar: null);
    await UserStorage.saveUser(_user!);
    notifyListeners();
  }

  /// Clear user on logout.
  Future<void> clearUser() async {
    _user = null;
    _pendingAvatarBytes = null;
    await UserStorage.clearUser();
    notifyListeners();
  }
}
