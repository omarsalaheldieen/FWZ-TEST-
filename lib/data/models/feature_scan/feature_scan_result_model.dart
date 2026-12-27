class FeatureScanUserModel {
  final String id;
  final String displayName;

  const FeatureScanUserModel({required this.id, required this.displayName});

  factory FeatureScanUserModel.fromJson(Map<String, dynamic> json) =>
      FeatureScanUserModel(
        id: json['id'] as String? ?? '',
        displayName: json['displayName'] as String? ?? '',
      );
}

class FeatureScanFeatureModel {
  final String id;
  final String name;

  const FeatureScanFeatureModel({required this.id, required this.name});

  factory FeatureScanFeatureModel.fromJson(Map<String, dynamic> json) =>
      FeatureScanFeatureModel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
      );
}

/// Known [FeatureScanResultModel.reasonCode] values. Raw strings, so an
/// unknown code falls back to the generic message.
class FeatureScanReasonCode {
  FeatureScanReasonCode._();

  static const notEntered = 'NOT_ENTERED';
  static const notEntitled = 'NOT_ENTITLED';
  static const alreadyFullyUsed = 'ALREADY_FULLY_USED';
  static const wrongDay = 'WRONG_DAY';
  static const duplicateScan = 'DUPLICATE_SCAN';
}

/// POST /feature-scans result. Always HTTP 200: the outcome is
/// [isSuccessful] and [reasonCode]; only real request failures throw.
class FeatureScanResultModel {
  final bool isSuccessful;
  final String? reasonCode;
  final String? scannedAt;
  final FeatureScanUserModel? user;
  final FeatureScanFeatureModel? feature;

  /// Remaining scan allowance for this feature after this scan, if any.
  final int? remaining;

  const FeatureScanResultModel({
    required this.isSuccessful,
    this.reasonCode,
    this.scannedAt,
    this.user,
    this.feature,
    this.remaining,
  });

  factory FeatureScanResultModel.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'] as Map<String, dynamic>?;
    final featureJson = json['feature'] as Map<String, dynamic>?;
    return FeatureScanResultModel(
      isSuccessful: json['isSuccessful'] as bool? ?? false,
      reasonCode: json['reasonCode'] as String?,
      scannedAt: json['scannedAt'] as String?,
      user: userJson != null ? FeatureScanUserModel.fromJson(userJson) : null,
      feature: featureJson != null
          ? FeatureScanFeatureModel.fromJson(featureJson)
          : null,
      remaining: (json['remaining'] as num?)?.toInt(),
    );
  }
}
