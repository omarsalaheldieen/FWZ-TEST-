import 'package:fwz/core/utils/image_url.dart';
import 'package:fwz/data/models/prize/redemption_model.dart';

// Review
class RedemptionReviewUser {
  final String id;
  final String username;
  final String displayName;
  final String? avatar;

  const RedemptionReviewUser({
    required this.id,
    required this.username,
    required this.displayName,
    this.avatar,
  });

  factory RedemptionReviewUser.fromJson(Map<String, dynamic> json) {
    return RedemptionReviewUser(
      id: json['id'] as String? ?? '',
      username: json['username'] as String? ?? '',
      displayName: (json['displayName'] as String? ?? '').trim(),
      avatar: resolveImageUrl(json['avatar']),
    );
  }

  /// displayName, or username when it's blank.
  String get label => displayName.isNotEmpty ? displayName : username;
}

/// The scanned attendee's eligibility (same shape as the context endpoint).
class RedemptionReviewEligibility {
  final bool canRedeem;
  final String? reasonCode;
  final RedemptionTicketTypeRef? ticketType;

  const RedemptionReviewEligibility({
    required this.canRedeem,
    this.reasonCode,
    this.ticketType,
  });

  factory RedemptionReviewEligibility.fromJson(Map<String, dynamic> json) {
    final tt = json['ticketType'];
    return RedemptionReviewEligibility(
      canRedeem: json['canRedeem'] as bool? ?? false,
      reasonCode: json['reasonCode'] as String?,
      ticketType: tt is Map<String, dynamic>
          ? RedemptionTicketTypeRef.fromJson(tt)
          : null,
    );
  }
}

/// One line of the reviewed reservation (adds `remaining` and `isActive`).
class RedemptionReviewItem {
  final String prizeId;
  final String title;
  final String? image;
  final int quantity;
  final int unitPoints;
  final int linePoints;
  final int? remaining;
  final bool isActive;

  const RedemptionReviewItem({
    required this.prizeId,
    required this.title,
    this.image,
    required this.quantity,
    required this.unitPoints,
    required this.linePoints,
    this.remaining,
    required this.isActive,
  });

  factory RedemptionReviewItem.fromJson(Map<String, dynamic> json) {
    return RedemptionReviewItem(
      prizeId: json['prizeId'] as String? ?? '',
      title: (json['title'] as String? ?? '').trim(),
      image: resolveImageUrl(json['image']),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      unitPoints: (json['unitPoints'] as num?)?.toInt() ?? 0,
      linePoints: (json['linePoints'] as num?)?.toInt() ?? 0,
      remaining: (json['remaining'] as num?)?.toInt(),
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}

/// POST /redemptions/review response.
class RedemptionReviewModel {
  final RedemptionReviewUser user;
  final RedemptionReviewEligibility eligibility;
  final int balance;

  /// Null when the attendee has no confirmed reservation yet (not an error).
  final String? reservationId;
  final ReservationStatus? status;
  final DateTime? expiresAt;
  final int? secondsRemaining;
  final List<RedemptionReviewItem> items;
  final int totalPoints;

  const RedemptionReviewModel({
    required this.user,
    required this.eligibility,
    required this.balance,
    this.reservationId,
    this.status,
    this.expiresAt,
    this.secondsRemaining,
    this.items = const [],
    required this.totalPoints,
  });

  /// True only for a PENDING reservation (shows the confirm sheet).
  bool get hasPendingReservation =>
      reservationId != null &&
      reservationId!.isNotEmpty &&
      status == ReservationStatus.pending;

  int get totalQuantity =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  factory RedemptionReviewModel.fromJson(Map<String, dynamic> json) {
    return RedemptionReviewModel(
      user: RedemptionReviewUser.fromJson(
        json['user'] as Map<String, dynamic>? ?? const {},
      ),
      eligibility: RedemptionReviewEligibility.fromJson(
        json['eligibility'] as Map<String, dynamic>? ?? const {},
      ),
      balance: (json['balance'] as num?)?.toInt() ?? 0,
      reservationId: json['reservationId'] as String?,
      status: json['status'] == null
          ? null
          : reservationStatusFrom(json['status'] as String?),
      expiresAt: DateTime.tryParse(json['expiresAt'] as String? ?? ''),
      secondsRemaining: (json['secondsRemaining'] as num?)?.toInt(),
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => RedemptionReviewItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalPoints: (json['totalPoints'] as num?)?.toInt() ?? 0,
    );
  }
}

// Confirm
class RedemptionConfirmItem {
  final String prizeId;
  final String title;
  final int quantity;
  final int pointsSpent;

  const RedemptionConfirmItem({
    required this.prizeId,
    required this.title,
    required this.quantity,
    required this.pointsSpent,
  });

  factory RedemptionConfirmItem.fromJson(Map<String, dynamic> json) {
    return RedemptionConfirmItem(
      prizeId: json['prizeId'] as String? ?? '',
      title: (json['title'] as String? ?? '').trim(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      pointsSpent: (json['pointsSpent'] as num?)?.toInt() ?? 0,
    );
  }
}

/// POST /redemptions/confirm response.
class RedemptionConfirmResultModel {
  final String userId;
  final String eventId;
  final List<RedemptionConfirmItem> items;
  final int totalPointsSpent;
  final DateTime? redeemedAt;

  const RedemptionConfirmResultModel({
    required this.userId,
    required this.eventId,
    this.items = const [],
    required this.totalPointsSpent,
    this.redeemedAt,
  });

  factory RedemptionConfirmResultModel.fromJson(Map<String, dynamic> json) {
    return RedemptionConfirmResultModel(
      userId: json['userId'] as String? ?? '',
      eventId: json['eventId'] as String? ?? '',
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => RedemptionConfirmItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalPointsSpent: (json['totalPointsSpent'] as num?)?.toInt() ?? 0,
      redeemedAt: DateTime.tryParse(json['redeemedAt'] as String? ?? ''),
    );
  }
}
