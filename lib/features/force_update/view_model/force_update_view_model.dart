import 'package:fwz/core/app/providers/version_provider.dart';

/// Thin view model for ForceUpdatePage (keeps the page off VersionProvider).
class ForceUpdateViewModel {
  final VersionProvider _versionProvider;

  ForceUpdateViewModel({required VersionProvider versionProvider})
    : _versionProvider = versionProvider;

  Future<void> openStore() => _versionProvider.openStore();
}
