import 'package:flutter/widgets.dart';

/// Runs [onSettled] once per loading → settled transition of a ViewModel.
/// Attach [handleWatchedProviderChange] to every provider it watches.
mixin SettleOnceMixin on ChangeNotifier {
  bool _wasLoading = true;

  /// The VM's own combined loading state. Must be a fresh computation
  /// (a getter, not a cached field) — evaluated on every call.
  bool get isLoading;

  /// Fires once per loading → settled transition. Logging only: never call
  /// setState/notifyListeners from here.
  void onSettled() {}

  /// The single listener callback to attach to every watched provider.
  void handleWatchedProviderChange() {
    final loading = isLoading;
    if (_wasLoading && !loading) {
      onSettled();
    }
    _wasLoading = loading;
    notifyListeners();
  }
}

/// [SettleOnceMixin] for `State` sections. Doesn't call setState:
/// `context.watch` in build() already handles the rebuild.
mixin SettleOnceStateMixin<T extends StatefulWidget> on State<T> {
  bool _wasLoading = true;

  /// Same contract as [SettleOnceMixin.isLoading].
  bool computeIsLoading();

  /// Same contract as [SettleOnceMixin.onSettled].
  void onSettled() {}

  /// The single listener callback to attach to every watched provider.
  void handleWatchedProviderChange() {
    final loading = computeIsLoading();
    if (_wasLoading && !loading) {
      onSettled();
    }
    _wasLoading = loading;
  }
}
