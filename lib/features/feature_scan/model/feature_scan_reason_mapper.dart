import 'package:fwz/data/models/feature_scan/feature_scan_result_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Localized title/message for a feature scan's reasonCode.
class FeatureScanReasonMapper {
  FeatureScanReasonMapper._();

  static String mapTitle(String? reasonCode, BuildContext context) {
    final l = AppLocalizations.of(context)!;
    switch (reasonCode) {
      case FeatureScanReasonCode.notEntered:
        return l.featureScanTitleNotEntered;
      case FeatureScanReasonCode.notEntitled:
        return l.featureScanTitleNotEntitled;
      case FeatureScanReasonCode.alreadyFullyUsed:
        return l.featureScanTitleAlreadyFullyUsed;
      case FeatureScanReasonCode.wrongDay:
        return l.featureScanTitleWrongDay;
      case FeatureScanReasonCode.duplicateScan:
        return l.featureScanTitleDuplicateScan;
      default:
        return l.featureScanTitleUnknown;
    }
  }

  static String mapMessage(String? reasonCode, BuildContext context) {
    final l = AppLocalizations.of(context)!;
    switch (reasonCode) {
      case FeatureScanReasonCode.notEntered:
        return l.featureScanReasonNotEntered;
      case FeatureScanReasonCode.notEntitled:
        return l.featureScanReasonNotEntitled;
      case FeatureScanReasonCode.alreadyFullyUsed:
        return l.featureScanReasonAlreadyFullyUsed;
      case FeatureScanReasonCode.wrongDay:
        return l.featureScanReasonWrongDay;
      case FeatureScanReasonCode.duplicateScan:
        return l.featureScanReasonDuplicateScan;
      default:
        return l.featureScanReasonUnknown;
    }
  }
}
