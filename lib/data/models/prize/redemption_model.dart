import 'package:fwz/core/utils/hex_color.dart';
import 'package:fwz/core/utils/image_url.dart';
import 'package:material_ui/material_ui.dart';

/// A ticket tier on GET /redemptions/me/context.
class RedemptionTicketTypeRef {
  final String id;
  final String title;

  /// Tier color as hex (see [color]).
  final String iconColor;

  const RedemptionTicketTypeRef({
    required this.id,
    required this.title,
    this.iconColor = kTierFallbackHex,
  });

  factory RedemptionTicketTypeRef.fromJson(Map<String, dynamic> json) {
    return RedemptionTicketTypeRef(
      id: json['id'] as String? ?? '',
      title: (json['title'] as String? ?? '').trim(),
      iconColor: json['iconColor'] as String? ?? kTierFallbackHex,
    );
  }

  /// [iconColor] as a Color (grey fallback).
  Color get color => parseHexColor(iconColor) ?? kTierFallbackColor;
}

/// GET /redemptions/me/context. [balance] is the spendable balance and wins
/// over ScoreProvider's points if they differ.
class RedemptionContextModel {
  /// Whether the user may create/modify a redemption request at all.
  final bool canRedeem;

  /// Why [canRedeem] is false (any non-null value means blocked).
  final String? reasonCode;

  /// The user's current ticket tier. Null when they hold no ticket, which
  /// is itself a common cause of [canRedeem] being false.
  final RedemptionTicketTypeRef? ticketType;

  /// Spendable points.
  final int balance;

  const RedemptionContextModel({
    required this.canRedeem,
    this.reasonCode,
    this.ticketType,
    required this.balance,
  });

  /// Before the first fetch: blocked, zero balance.
  const RedemptionContextModel.empty()
    : canRedeem = false,
      reasonCode = null,
      ticketType = null,
      balance = 0;

  factory RedemptionContextModel.fromJson(Map<String, dynamic> json) {
    final tt = json['ticketType'];
    return RedemptionContextModel(
      canRedeem: json['canRedeem'] as bool? ?? false,
      reasonCode: json['reasonCode'] as String?,
      ticketType: tt is Map<String, dynamic>
          ? RedemptionTicketTypeRef.fromJson(tt)
          : null,
      balance: (json['balance'] as num?)?.toInt() ?? 0,
    );
  }
}

// Selection (draft basket)
/// One line in the draft basket. Availability fields are present here but
/// NOT on the reservation's own item shape.
class RedemptionSelectionItem {
  final String prizeId;
  final String title;
  final String? image;
  final int requiredPoints;
  final int quantity;
  final int lineTotal;

  /// Availability verdict, e.g. "AVAILABLE" (unknown values = unavailable).
  final String availability;

  /// Remaining stock, when the server reports it.
  final int? remaining;

  const RedemptionSelectionItem({
    required this.prizeId,
    required this.title,
    this.image,
    required this.requiredPoints,
    required this.quantity,
    required this.lineTotal,
    required this.availability,
    this.remaining,
  });

  bool get isAvailable => availability.toUpperCase() == 'AVAILABLE';

  factory RedemptionSelectionItem.fromJson(Map<String, dynamic> json) {
    return RedemptionSelectionItem(
      prizeId: json['prizeId'] as String? ?? '',
      title: (json['title'] as String? ?? '').trim(),
      image: resolveImageUrl(json['image']),
      requiredPoints: (json['requiredPoints'] as num?)?.toInt() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      lineTotal: (json['lineTotal'] as num?)?.toInt() ?? 0,
      availability: (json['availability'] as String? ?? '').trim(),
      remaining: (json['remaining'] as num?)?.toInt(),
    );
  }
}

/// GET / PUT /redemptions/me/selection
class RedemptionSelectionModel {
  final DateTime? updatedAt;
  final List<RedemptionSelectionItem> items;
  final int totalPoints;

  const RedemptionSelectionModel({
    this.updatedAt,
    this.items = const [],
    this.totalPoints = 0,
  });

  const RedemptionSelectionModel.empty()
    : updatedAt = null,
      items = const [],
      totalPoints = 0;

  bool get isEmpty => items.isEmpty;

  /// Total units across all lines — this is what the floating "N Added"
  /// pill counts, NOT the number of distinct prizes.
  int get totalQuantity =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  /// prizeId → quantity, for seeding the grid's per-card steppers without
  /// an O(n) scan per card.
  Map<String, int> get quantityByPrizeId => {
    for (final item in items) item.prizeId: item.quantity,
  };

  factory RedemptionSelectionModel.fromJson(Map<String, dynamic> json) {
    return RedemptionSelectionModel(
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
      items: (json['items'] as List<dynamic>? ?? [])
          .map(
            (e) => RedemptionSelectionItem.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      totalPoints: (json['totalPoints'] as num?)?.toInt() ?? 0,
    );
  }
}

// Reservation (confirmed request)
/// One line in a confirmed reservation (`unitPoints`, and no availability
/// fields, unlike the selection item).
class RedemptionReservationItem {
  final String prizeId;
  final String title;
  final String? image;
  final int quantity;
  final int unitPoints;
  final int lineTotal;

  const RedemptionReservationItem({
    required this.prizeId,
    required this.title,
    this.image,
    required this.quantity,
    required this.unitPoints,
    required this.lineTotal,
  });

  factory RedemptionReservationItem.fromJson(Map<String, dynamic> json) {
    return RedemptionReservationItem(
      prizeId: json['prizeId'] as String? ?? '',
      title: (json['title'] as String? ?? '').trim(),
      image: resolveImageUrl(json['image']),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      unitPoints: (json['unitPoints'] as num?)?.toInt() ?? 0,
      lineTotal: (json['lineTotal'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Reservation status; an unknown value maps to [unknown] and is never
/// treated as active.
enum ReservationStatus { pending, cancelled, completed, expired, unknown }

ReservationStatus reservationStatusFrom(String? raw) {
  switch ((raw ?? '').toUpperCase()) {
    case 'PENDING':
      return ReservationStatus.pending;
    case 'CANCELLED':
    case 'CANCELED':
      return ReservationStatus.cancelled;
    case 'COMPLETED':
      return ReservationStatus.completed;
    case 'EXPIRED':
      return ReservationStatus.expired;
    default:
      return ReservationStatus.unknown;
  }
}

/// POST / GET / PUT /redemptions/me/reservation
class RedemptionReservationModel {
  final String id;
  final ReservationStatus status;
  final int itemCount;
  final DateTime? expiresAt;

  /// The server's countdown at response time; only seeds the ticker
  /// ([remainingFrom] uses [expiresAt] afterwards).
  final int secondsRemaining;

  final List<RedemptionReservationItem> items;
  final int totalPoints;

  const RedemptionReservationModel({
    required this.id,
    required this.status,
    required this.itemCount,
    this.expiresAt,
    required this.secondsRemaining,
    this.items = const [],
    required this.totalPoints,
  });

  bool get isPending => status == ReservationStatus.pending;

  /// True when this reservation should still be shown as active.
  bool get isActive => isPending && remainingFrom(DateTime.now()) > 0;

  /// Seconds left as of [now], derived from [expiresAt] when available and
  /// falling back to the server's own seed when it isn't. Never negative.
  int remainingFrom(DateTime now) {
    final exp = expiresAt;
    if (exp == null) return secondsRemaining < 0 ? 0 : secondsRemaining;
    final diff = exp.difference(now).inSeconds;
    return diff < 0 ? 0 : diff;
  }

  /// Total units across all lines.
  int get totalQuantity =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  factory RedemptionReservationModel.fromJson(Map<String, dynamic> json) {
    return RedemptionReservationModel(
      id: json['id'] as String? ?? '',
      status: reservationStatusFrom(json['status'] as String?),
      itemCount: (json['itemCount'] as num?)?.toInt() ?? 0,
      expiresAt: DateTime.tryParse(json['expiresAt'] as String? ?? ''),
      secondsRemaining: (json['secondsRemaining'] as num?)?.toInt() ?? 0,
      items: (json['items'] as List<dynamic>? ?? [])
          .map(
            (e) =>
                RedemptionReservationItem.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      totalPoints: (json['totalPoints'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Body for the selection and reservation PUTs; both replace the whole
/// list. [confirmed] is sent for the reservation PUT only.
class RedemptionItemsRequest {
  final Map<String, int> quantityByPrizeId;
  final bool? confirmed;

  const RedemptionItemsRequest({
    required this.quantityByPrizeId,
    this.confirmed,
  });

  Map<String, dynamic> toJson() => {
    'items': [
      for (final entry in quantityByPrizeId.entries)
        // A zero quantity is expressed by leaving the line out.
        if (entry.value > 0) {'prizeId': entry.key, 'quantity': entry.value},
    ],
    if (confirmed != null) 'confirmed': confirmed,
  };
}
