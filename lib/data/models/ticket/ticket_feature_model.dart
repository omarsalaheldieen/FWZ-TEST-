/// Feature type shared by ticket and owned-ticket features (drives icons).
enum TicketFeatureType {
  text,
  scan,
  code,
  unknown;

  static TicketFeatureType fromString(String? raw) {
    switch ((raw ?? '').toUpperCase()) {
      case 'TEXT':
        return TicketFeatureType.text;
      case 'SCAN':
        return TicketFeatureType.scan;
      case 'CODE':
        return TicketFeatureType.code;
      default:
        return TicketFeatureType.unknown;
    }
  }
}

/// A ticket type's feature (GET /tickets/:id), shown before purchase.
class TicketFeatureModel {
  final String id;
  final String name;
  final String description;
  final TicketFeatureType type;
  final int quantity;

  const TicketFeatureModel({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    this.quantity = 1,
  });

  factory TicketFeatureModel.fromJson(Map<String, dynamic> json) =>
      TicketFeatureModel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        type: TicketFeatureType.fromString(json['type'] as String?),
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      );
}

/// SCAN-type feature usage state — GET /user-tickets/me/:id's
/// `features[].status`.
enum TicketFeatureScanStatus {
  available,
  used,
  unknown;

  static TicketFeatureScanStatus fromString(String? raw) {
    switch ((raw ?? '').toUpperCase()) {
      case 'AVAILABLE':
        return TicketFeatureScanStatus.available;
      case 'USED':
        return TicketFeatureScanStatus.used;
      default:
        return TicketFeatureScanStatus.unknown;
    }
  }
}

/// CODE-type feature usage state — GET /user-tickets/me/:id's
/// `features[].codeStatus`.
enum TicketFeatureCodeStatus {
  available,

  /// Kept for older responses; the API returns the code directly.
  revealed,
  used,
  unknown;

  static TicketFeatureCodeStatus fromString(String? raw) {
    switch ((raw ?? '').toUpperCase()) {
      case 'AVAILABLE':
        return TicketFeatureCodeStatus.available;
      case 'REVEALED':
        return TicketFeatureCodeStatus.revealed;
      case 'USED':
      case 'REDEEMED':
        return TicketFeatureCodeStatus.used;
      default:
        return TicketFeatureCodeStatus.unknown;
    }
  }
}

/// An owned ticket's feature (GET /user-tickets/me/:id) with usage state.
class UserTicketFeatureModel {
  final String featureId;
  final String name;
  final String description;
  final TicketFeatureType type;
  final int quantity;
  final int? usedCount; // SCAN only
  final TicketFeatureScanStatus? status; // SCAN only
  final String? code; // CODE only; null until revealed
  final TicketFeatureCodeStatus? codeStatus; // CODE only

  const UserTicketFeatureModel({
    required this.featureId,
    required this.name,
    required this.description,
    required this.type,
    this.quantity = 1,
    this.usedCount,
    this.status,
    this.code,
    this.codeStatus,
  });

  factory UserTicketFeatureModel.fromJson(Map<String, dynamic> json) =>
      UserTicketFeatureModel(
        featureId: json['featureId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        type: TicketFeatureType.fromString(json['type'] as String?),
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
        usedCount: (json['usedCount'] as num?)?.toInt(),
        status: json['status'] != null
            ? TicketFeatureScanStatus.fromString(json['status'] as String?)
            : null,
        code: json['code'] as String?,
        codeStatus: json['codeStatus'] != null
            ? TicketFeatureCodeStatus.fromString(json['codeStatus'] as String?)
            : null,
      );
}
