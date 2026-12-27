class EntryScanUserModel {
  final String id;
  final String displayName;
  final String? firstName;
  final String? lastName;
  final String? avatar;

  const EntryScanUserModel({
    required this.id,
    required this.displayName,
    this.firstName,
    this.lastName,
    this.avatar,
  });

  factory EntryScanUserModel.fromJson(Map<String, dynamic> json) {
    return EntryScanUserModel(
      id: json['id']?.toString() ?? '',
      displayName: json['displayName'] as String? ?? '',
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      avatar: json['avatar'] as String?,
    );
  }
}

class EntryScanTicketTypeModel {
  final String id;
  final String title;
  final String? iconColor;

  const EntryScanTicketTypeModel({
    required this.id,
    required this.title,
    this.iconColor,
  });

  factory EntryScanTicketTypeModel.fromJson(Map<String, dynamic> json) {
    return EntryScanTicketTypeModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      iconColor: json['iconColor'] as String?,
    );
  }
}

class EntryScanTicketModel {
  final String id;
  final String title;
  final EntryScanTicketTypeModel? ticketType;

  const EntryScanTicketModel({
    required this.id,
    required this.title,
    this.ticketType,
  });

  factory EntryScanTicketModel.fromJson(Map<String, dynamic> json) {
    final typeJson = json['ticketType'] as Map<String, dynamic>?;
    return EntryScanTicketModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      ticketType: typeJson != null
          ? EntryScanTicketTypeModel.fromJson(typeJson)
          : null,
    );
  }
}

class EntryScanUserTicketModel {
  final String id;
  final String status;
  final String? previousScanAt;
  final EntryScanTicketModel? ticket;
  final String? purchasedAt;

  const EntryScanUserTicketModel({
    required this.id,
    required this.status,
    this.previousScanAt,
    this.ticket,
    this.purchasedAt,
  });

  factory EntryScanUserTicketModel.fromJson(Map<String, dynamic> json) {
    final ticketJson = json['ticket'] as Map<String, dynamic>?;
    return EntryScanUserTicketModel(
      id: json['id']?.toString() ?? '',
      status: json['status'] as String? ?? '',
      previousScanAt: json['previousScanAt'] as String?,
      ticket: ticketJson != null
          ? EntryScanTicketModel.fromJson(ticketJson)
          : null,
      purchasedAt: json['purchasedAt'] as String?,
    );
  }
}

/// Known [EntryScanResultModel.reasonCode] values. Raw strings, so an
/// unknown code falls back to the generic message.
class ScanReasonCode {
  ScanReasonCode._();

  static const noUser = 'NO_USER';
  static const noTicket = 'NO_TICKET';
  static const wrongEvent = 'WRONG_EVENT';
  static const wrongDay = 'WRONG_DAY';
  static const outsideScanWindow = 'OUTSIDE_SCAN_WINDOW';
  static const alreadyUsed = 'ALREADY_USED';
  static const ticketInvalidated = 'TICKET_INVALIDATED';
  static const duplicateScan = 'DUPLICATE_SCAN';
}

/// POST /entry-scans result. Always HTTP 200: the outcome is [isSuccessful]
/// and [reasonCode]; only real request failures throw.
class EntryScanResultModel {
  final bool isSuccessful;
  final String? reasonCode;
  final String? scannedAt;
  final EntryScanUserModel? user;
  final EntryScanUserTicketModel? userTicket;

  const EntryScanResultModel({
    required this.isSuccessful,
    this.reasonCode,
    this.scannedAt,
    this.user,
    this.userTicket,
  });

  factory EntryScanResultModel.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'] as Map<String, dynamic>?;
    final userTicketJson = json['userTicket'] as Map<String, dynamic>?;
    return EntryScanResultModel(
      isSuccessful: json['isSuccessful'] as bool? ?? false,
      reasonCode: json['reasonCode'] as String?,
      scannedAt: json['scannedAt'] as String?,
      user: userJson != null ? EntryScanUserModel.fromJson(userJson) : null,
      userTicket: userTicketJson != null
          ? EntryScanUserTicketModel.fromJson(userTicketJson)
          : null,
    );
  }
}
