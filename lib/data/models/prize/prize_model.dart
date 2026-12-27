import 'package:fwz/core/eligibility/ticket_tier_eligibility.dart';
import 'package:fwz/core/utils/image_url.dart';

/// A ticket tier that can redeem a prize ({id, title} only).
class PrizeTicketTypeRef {
  final String id;
  final String title;

  const PrizeTicketTypeRef({required this.id, required this.title});

  factory PrizeTicketTypeRef.fromJson(Map<String, dynamic> json) {
    return PrizeTicketTypeRef(
      id: json['id'] as String? ?? '',
      title: (json['title'] as String? ?? '').trim(),
    );
  }
}

/// GET /prizes item (a per-user catalog).
class PrizeModel {
  final String id;
  final String eventId;
  final String title;
  final String? description;
  final String? image;
  final String? thumbnail;
  final int requiredPoints;
  final int maxPerUser;
  final bool isSoldOut;
  final bool isActive;
  final List<PrizeTicketTypeRef> ticketTypes;

  // Per-user fields
  /// Redeemed count, or the draft count when [mySource] is 'DRAFT' (then it
  /// isn't subtracted from the allowance; the draft is tracked separately).
  final int myQuantity;

  /// Where [myQuantity] comes from ('DRAFT' or a lifetime count).
  final String? mySource;

  /// Whether the user's ticket tier allows this prize (per prize; overall
  /// eligibility is `canRedeem` on GET /redemptions/me/context).
  final bool isEligible;

  /// Machine code for [isEligible] being false (not display text).
  final String? ineligibleReason;

  // Stock fields (not sent by the API yet; the defaults keep them inert)
  /// Total units of this prize ever stocked. Display/debugging only —
  /// [remainingQuantity] is what selection logic clamps against.
  final int quantity;

  /// Units left for all users (not this user's allowance). Missing means
  /// unknown (9999); an explicit 0 means out of stock.
  final int remainingQuantity;

  /// Units of this prize redeemed so far, across all users. Display only.
  final int redeemedUnits;

  const PrizeModel({
    required this.id,
    required this.eventId,
    required this.title,
    this.description,
    this.image,
    this.thumbnail,
    required this.requiredPoints,
    required this.maxPerUser,
    required this.isSoldOut,
    required this.isActive,
    this.ticketTypes = const [],
    this.myQuantity = 0,
    this.mySource,
    this.isEligible = true,
    this.ineligibleReason,
    this.quantity = 0,
    this.remainingQuantity = 9999,
    this.redeemedUnits = 0,
  });

  /// Full image first, thumbnail as fallback.
  String? get displayImage => image ?? thumbnail;

  /// Claimable at all (points are checked separately in
  /// PrizesViewModel.hasEnoughPoints).
  bool get isRedeemable =>
      isActive && !isSoldOut && !isOutOfStock && isEligible && !isMaxedOut;

  /// No units left for anyone, even if [isSoldOut] isn't set yet.
  bool get isOutOfStock => remainingQuantity <= 0;

  /// False when [myQuantity] only echoes the draft ([mySource] 'DRAFT').
  bool get _myQuantityIsLifetimeConsumed => mySource != 'DRAFT';

  /// The per-user allowance is used up ([maxPerUser] 0 means no limit;
  /// never true for a draft).
  bool get isMaxedOut =>
      maxPerUser > 0 &&
      _myQuantityIsLifetimeConsumed &&
      myQuantity >= maxPerUser;

  /// This user's remaining headroom (9999 when unlimited); a draft isn't
  /// subtracted.
  int get remainingAllowance {
    if (maxPerUser <= 0) return 9999;
    final consumed = _myQuantityIsLifetimeConsumed ? myQuantity : 0;
    return (maxPerUser - consumed).clamp(0, maxPerUser);
  }

  /// Stepper ceiling: the smaller of [remainingAllowance] and the stock.
  int get maxSelectable => remainingAllowance < remainingQuantity
      ? remainingAllowance
      : remainingQuantity;

  /// [ticketTypes] the locked overlay may name (Gold/Regular), or all of
  /// them when neither is present.
  List<PrizeTicketTypeRef> get lockedBoxTicketTypes {
    if (ticketTypes.isEmpty) return const [];
    final visible = ticketTypes
        .where((t) => TicketTierEligibility.isVisibleInLockedBox(t.title))
        .toList();
    return visible.isEmpty ? ticketTypes : visible;
  }

  factory PrizeModel.fromJson(Map<String, dynamic> json) {
    return PrizeModel(
      id: json['id'] as String,
      eventId: json['eventId'] as String? ?? '',
      title: (json['title'] as String? ?? '').trim(),
      description: json['description'] as String?,
      image: resolveImageUrl(json['image']),
      thumbnail: resolveImageUrl(json['thumbnail']),
      requiredPoints: (json['requiredPoints'] as num?)?.toInt() ?? 0,
      maxPerUser: (json['maxPerUser'] as num?)?.toInt() ?? 1,
      isSoldOut: json['isSoldOut'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? true,
      ticketTypes: (json['ticketTypes'] as List<dynamic>? ?? [])
          .map((e) => PrizeTicketTypeRef.fromJson(e as Map<String, dynamic>))
          .toList(),
      myQuantity: (json['myQuantity'] as num?)?.toInt() ?? 0,
      mySource: json['mySource'] as String?,
      isEligible: json['isEligible'] as bool? ?? true,
      ineligibleReason: json['ineligibleReason'] as String?,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      // Missing key: 9999 (unknown); an explicit 0 stays 0.
      remainingQuantity: json.containsKey('remainingQuantity')
          ? ((json['remainingQuantity'] as num?)?.toInt() ?? 9999)
          : 9999,
      redeemedUnits: (json['redeemedUnits'] as num?)?.toInt() ?? 0,
    );
  }
}
