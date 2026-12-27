import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:upgrader/upgrader.dart';
import 'package:url_launcher/url_launcher.dart';

/// Headless `upgrader` check: force update when the store version is newer.
/// Fails open (no forced update) on any error.
class VersionProvider extends ChangeNotifier {
  VersionProvider._();
  static final VersionProvider instance = VersionProvider._();

  static const String _androidStoreUrl =
      'https://play.google.com/store/apps/details?id=com.fwz';
  static const String _iosStoreUrl = 'https://apps.apple.com/app/id6782873966';

  late final Upgrader _upgrader = Upgrader(
    debugLogging: kDebugMode,
    // Set to true (debug only) to preview the force-update page.
    debugDisplayAlways: false,
  );

  bool _initialized = false;
  bool get isInitialized => _initialized;

  bool _mustForceUpdate = false;
  bool get mustForceUpdate => _mustForceUpdate;

  /// Runs once at startup (AppBootstrap._init()).
  Future<void> checkForUpdate() async {
    log.info('[VersionProvider] Checking for app update…');
    try {
      await _upgrader.initialize();
      _mustForceUpdate = _isInstalledBelowStore();
      log.info(
        '[VersionProvider] Check complete — installed=${_upgrader.currentInstalledVersion} '
        'storeLatest=${_upgrader.currentAppStoreVersion} '
        'mustForceUpdate=$_mustForceUpdate',
      );
    } catch (e, st) {
      _mustForceUpdate = false;
      log.error(
        '[VersionProvider] checkForUpdate failed — failing open',
        e,
        st,
      );
    } finally {
      _initialized = true;
      notifyListeners();
    }
  }

  /// True when the installed version is behind the store version; false if
  /// either is unknown.
  bool _isInstalledBelowStore() {
    final installed = _upgrader.currentInstalledVersion;
    final storeLatest = _upgrader.currentAppStoreVersion;
    if (installed == null || storeLatest == null) return false;
    return _compareVersions(installed, storeLatest) < 0;
  }

  /// Compares "X.Y.Z" versions: <0 if [a] < [b], 0 if equal, >0 otherwise.
  /// Missing or non-numeric parts count as 0.
  int _compareVersions(String a, String b) {
    final partsA = a.split('.').map((p) => int.tryParse(p) ?? 0).toList();
    final partsB = b.split('.').map((p) => int.tryParse(p) ?? 0).toList();
    for (var i = 0; i < 3; i++) {
      final valA = i < partsA.length ? partsA[i] : 0;
      final valB = i < partsB.length ? partsB[i] : 0;
      if (valA != valB) return valA - valB;
    }
    return 0;
  }

  /// Starts Upgrader's "don't nag" cooldown; call right before showing a
  /// soft-update prompt (none exists yet).
  void markSoftUpdateShown() {
    log.info('[VersionProvider] Soft-update prompt shown — starting cooldown');
    _upgrader.saveLastAlerted();
  }

  /// Opens the store listing; falls back to a hardcoded URL on failure.
  Future<void> openStore() async {
    try {
      await _upgrader.sendUserToAppStore();
      log.info(
        '[VersionProvider] Opened store via Upgrader.sendUserToAppStore()',
      );
    } catch (e) {
      log.warning(
        '[VersionProvider] sendUserToAppStore() failed ($e) — falling back to hardcoded store URL',
      );
      try {
        final url = Uri.parse(Platform.isIOS ? _iosStoreUrl : _androidStoreUrl);
        await launchUrl(url, mode: LaunchMode.externalApplication);
        log.info('[VersionProvider] Opened store via fallback URL');
      } catch (fallbackError, fallbackSt) {
        log.error(
          '[VersionProvider] Fallback store launch also failed',
          fallbackError,
          fallbackSt,
        );
      }
    }
  }
}
