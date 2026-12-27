import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:material_ui/material_ui.dart';

/// Android button navigation vs gesture navigation (always gesture on iOS).
class NavigationModeProvider extends ChangeNotifier
    with WidgetsBindingObserver {
  NavigationModeProvider._() {
    if (Platform.isAndroid) {
      WidgetsBinding.instance.addObserver(this);
      unawaited(_refresh());
    }
  }

  static final NavigationModeProvider instance = NavigationModeProvider._();

  static const _channel = MethodChannel('com.fwz/navigation_mode');

  // Gesture until the first native read (and always on iOS).
  bool _isButtonNav = false;
  bool get isButtonNav => _isButtonNav;

  Future<void> _refresh() async {
    try {
      final mode = await _channel.invokeMethod<int>('getNavigationMode');
      // navigation_mode: 0 = 3-button, 1 = 2-button, 2 = gesture.
      final isButton = mode == 0 || mode == 1;
      if (isButton != _isButtonNav) {
        _isButtonNav = isButton;
        notifyListeners();
      }
    } catch (e) {
      log.warning(
        '[NavigationModeProvider] native read failed, defaulting to gesture: $e',
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_refresh());
    }
  }

  @override
  void dispose() {
    if (Platform.isAndroid) {
      WidgetsBinding.instance.removeObserver(this);
    }
    super.dispose();
  }
}
