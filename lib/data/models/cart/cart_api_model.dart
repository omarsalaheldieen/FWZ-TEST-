import 'package:fwz/core/utils/api_price.dart';
import 'package:fwz/core/utils/hex_color.dart';
import 'package:fwz/core/utils/image_url.dart';
import 'package:fwz/data/models/event/event_model.dart';

// Helpers
String _priceString(dynamic value) => apiPriceString(value, emptyAsZero: true);

int _parseInt(dynamic value, {int fallback = 0}) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

/// For values that can be fractional (e.g. a "7.5" percentage).
double _parseDouble(dynamic value, {double fallback = 0}) {
  if (value == null) return fallback;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? fallback;
  return fallback;
}

// Purchasable type
enum CartPurchasableType {
  ticket,
  unknown;

  static CartPurchasableType fromString(String? value) {
    switch (value?.toUpperCase()) {
      case 'TICKET':
        return CartPurchasableType.ticket;
      default:
        return CartPurchasableType.unknown;
    }
  }

  String get apiValue {
    switch (this) {
      case CartPurchasableType.ticket:
        return 'TICKET';
      case CartPurchasableType.unknown:
        return 'UNKNOWN';
    }
  }
}

// Ticket type
class CartTicketTypeModel {
  final String id;
  final String title;
  final String iconColor;

  const CartTicketTypeModel({
    required this.id,
    required this.title,
    required this.iconColor,
  });

  factory CartTicketTypeModel.fromJson(Map<String, dynamic> json) =>
      CartTicketTypeModel(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        iconColor: json['iconColor'] as String? ?? kTierFallbackHex,
      );
}

// Event day
class CartEventDayModel {
  final String id;
  final String title;
  final String date;
  final String startTime;

  const CartEventDayModel({
    required this.id,
    required this.title,
    required this.date,
    required this.startTime,
  });

  factory CartEventDayModel.fromJson(Map<String, dynamic> json) =>
      CartEventDayModel(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        date: json['date'] as String? ?? '',
        startTime: json['startTime'] as String? ?? '',
      );
}

// Active discount
class CartDiscountModel {
  final String id;
  final String bannerText;
  final double percentage;

  /// Amount this discount takes off one unit (from the API).
  final String discountAmount;

  const CartDiscountModel({
    required this.id,
    required this.bannerText,
    required this.percentage,
    required this.discountAmount,
  });

  double get discountAmountValue => double.tryParse(discountAmount) ?? 0;

  factory CartDiscountModel.fromJson(Map<String, dynamic> json) =>
      CartDiscountModel(
        id: json['id'] as String? ?? '',
        bannerText: json['bannerText'] as String? ?? '',
        percentage: _parseDouble(json['percentage']),
        discountAmount: _priceString(json['discountAmount']),
      );
}

/// Cart-wide tiered discount (top level of GET /cart); null until a tier
/// is reached.
class CartAccumulativeDiscountModel {
  final String id;
  final int eligibleItemCount;
  final int targetTicketCount;
  final double maxDiscountPercentage;
  final double percentage;
  final String discountTotal;
  final String tierLabel;

  const CartAccumulativeDiscountModel({
    required this.id,
    required this.eligibleItemCount,
    required this.targetTicketCount,
    required this.maxDiscountPercentage,
    required this.percentage,
    required this.discountTotal,
    required this.tierLabel,
  });

  double get discountTotalValue => double.tryParse(discountTotal) ?? 0;

  factory CartAccumulativeDiscountModel.fromJson(Map<String, dynamic> json) =>
      CartAccumulativeDiscountModel(
        id: json['id'] as String? ?? '',
        eligibleItemCount: _parseInt(json['eligibleItemCount']),
        targetTicketCount: _parseInt(json['targetTicketCount']),
        maxDiscountPercentage: _parseDouble(json['maxDiscountPercentage']),
        percentage: _parseDouble(json['percentage']),
        discountTotal: _priceString(json['discountTotal']),
        tierLabel: json['tierLabel'] as String? ?? '',
      );
}

/// The same tier echoed per item, with per-unit amounts (unused by the UI).
class CartItemAccumulativeDiscountModel {
  final String id;
  final int eligibleItemCount;
  final int targetTicketCount;
  final double maxDiscountPercentage;
  final double percentage;
  final String baseAmount;
  final String discountAmount;
  final String tierLabel;

  const CartItemAccumulativeDiscountModel({
    required this.id,
    required this.eligibleItemCount,
    required this.targetTicketCount,
    required this.maxDiscountPercentage,
    required this.percentage,
    required this.baseAmount,
    required this.discountAmount,
    required this.tierLabel,
  });

  factory CartItemAccumulativeDiscountModel.fromJson(
    Map<String, dynamic> json,
  ) => CartItemAccumulativeDiscountModel(
    id: json['id'] as String? ?? '',
    eligibleItemCount: _parseInt(json['eligibleItemCount']),
    targetTicketCount: _parseInt(json['targetTicketCount']),
    maxDiscountPercentage: _parseDouble(json['maxDiscountPercentage']),
    percentage: _parseDouble(json['percentage']),
    baseAmount: _priceString(json['baseAmount']),
    discountAmount: _priceString(json['discountAmount']),
    tierLabel: json['tierLabel'] as String? ?? '',
  );
}

/// Progress toward the next accumulative tier; present from the first
/// eligible item, before any tier is reached.
class CartAccumulativeProgressModel {
  final int eligibleItemCount;
  final int targetTicketCount;
  final double maxDiscountPercentage;

  /// The discount percentage the cart has ALREADY earned at the current
  /// eligible item count — "0" until the first tier threshold is crossed.
  final double currentPercentage;

  /// Percentage unlocked by one more eligible ticket (from the server).
  final double nextPercentage;

  const CartAccumulativeProgressModel({
    required this.eligibleItemCount,
    required this.targetTicketCount,
    required this.maxDiscountPercentage,
    required this.currentPercentage,
    required this.nextPercentage,
  });

  factory CartAccumulativeProgressModel.fromJson(Map<String, dynamic> json) =>
      CartAccumulativeProgressModel(
        eligibleItemCount: _parseInt(json['eligibleItemCount']),
        targetTicketCount: _parseInt(json['targetTicketCount']),
        maxDiscountPercentage: _parseDouble(json['maxDiscountPercentage']),
        currentPercentage: _parseDouble(json['currentPercentage']),
        nextPercentage: _parseDouble(json['nextPercentage']),
      );
}

// Cart ticket
class CartTicketApiModel {
  final String id;
  final String title;
  final String? coverImage;

  /// The ticket's logo image (null falls back to the ticket icon).
  final String? logo;
  final CartTicketTypeModel? ticketType;
  final CartEventDayModel? eventDay;
  final String originalPrice;
  final String effectivePrice;
  final CartDiscountModel? activeDiscount;
  final List<SponsorModel> sponsors;

  const CartTicketApiModel({
    required this.id,
    required this.title,
    this.coverImage,
    this.logo,
    this.ticketType,
    this.eventDay,
    required this.originalPrice,
    required this.effectivePrice,
    this.activeDiscount,
    required this.sponsors,
  });

  bool get hasDiscount => activeDiscount != null;
  double get effectivePriceValue => double.tryParse(effectivePrice) ?? 0;
  double get originalPriceValue => double.tryParse(originalPrice) ?? 0;

  factory CartTicketApiModel.fromJson(Map<String, dynamic> json) {
    final ttJson = json['ticketType'] as Map<String, dynamic>?;
    final edJson = json['eventDay'] as Map<String, dynamic>?;
    final adJson = json['activeDiscount'] as Map<String, dynamic>?;

    return CartTicketApiModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      coverImage: resolveImageUrl(json['coverImage']),
      logo: resolveImageUrl(json['logo']),
      ticketType: ttJson != null ? CartTicketTypeModel.fromJson(ttJson) : null,
      eventDay: edJson != null ? CartEventDayModel.fromJson(edJson) : null,
      originalPrice: _priceString(json['originalPrice']),
      effectivePrice: _priceString(json['effectivePrice']),
      activeDiscount: adJson != null
          ? CartDiscountModel.fromJson(adJson)
          : null,
      sponsors: (json['sponsors'] as List<dynamic>? ?? [])
          .map((e) => SponsorModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

// Cart item
/// Upgrade details when a redemption code replaces an owned ticket.
class CartOwnedUpgradeModel {
  final String sourceUserTicketId;
  final String sourceTicketId;
  final String sourceTicketTitle;
  final String sourceTicketType;
  final String sourceStatus;
  final String sourceOriginalPrice;
  final String codeDiscountOnTarget;
  final String targetPriceAfterCode;
  final String payable;

  /// Event day (YYYY-MM-DD) of the owned ticket being replaced.
  final String? sourceEventDayDate;

  /// Tier icon color of the owned ticket being replaced.
  final String? sourceTicketIconColor;

  /// The code's discount percentage on the target ticket.
  final double? discountPercentage;

  const CartOwnedUpgradeModel({
    required this.sourceUserTicketId,
    required this.sourceTicketId,
    required this.sourceTicketTitle,
    required this.sourceTicketType,
    required this.sourceStatus,
    required this.sourceOriginalPrice,
    required this.codeDiscountOnTarget,
    required this.targetPriceAfterCode,
    required this.payable,
    this.sourceEventDayDate,
    this.sourceTicketIconColor,
    this.discountPercentage,
  });

  factory CartOwnedUpgradeModel.fromJson(Map<String, dynamic> json) =>
      CartOwnedUpgradeModel(
        sourceUserTicketId: json['sourceUserTicketId'] as String? ?? '',
        sourceTicketId: json['sourceTicketId'] as String? ?? '',
        sourceTicketTitle: json['sourceTicketTitle'] as String? ?? '',
        sourceTicketType: json['sourceTicketType'] as String? ?? '',
        sourceStatus: json['sourceStatus'] as String? ?? '',
        sourceOriginalPrice: _priceString(json['sourceOriginalPrice']),
        codeDiscountOnTarget: _priceString(json['codeDiscountOnTarget']),
        targetPriceAfterCode: _priceString(json['targetPriceAfterCode']),
        payable: _priceString(json['payable']),
        sourceEventDayDate: json['sourceEventDayDate'] as String?,
        sourceTicketIconColor: json['sourceTicketIconColor'] as String?,
        discountPercentage: json['discountPercentage'] != null
            ? _parseDouble(json['discountPercentage'])
            : null,
      );
}

class CartItemApiModel {
  final String id;
  final CartPurchasableType purchasableType;
  final String purchasableId;
  final String addedAt;
  final bool invalid;
  final String? invalidReason;
  final CartTicketApiModel? ticket;

  /// Final unit price after the ticket's own and the accumulative discount.
  final String finalPrice;

  /// This item's share of the cart-wide accumulative discount, if any.
  final CartItemAccumulativeDiscountModel? accumulativeDiscount;

  /// Redemption code applied to this item ([finalPrice] already includes it).
  final CartItemRedemptionCodeModel? redemptionCode;

  /// Set when a redemption code replaced an owned ticket.
  final CartOwnedUpgradeModel? ownedUpgrade;

  const CartItemApiModel({
    required this.id,
    required this.purchasableType,
    required this.purchasableId,
    required this.addedAt,
    required this.invalid,
    this.invalidReason,
    this.ticket,
    required this.finalPrice,
    this.accumulativeDiscount,
    this.redemptionCode,
    this.ownedUpgrade,
  });

  factory CartItemApiModel.fromJson(Map<String, dynamic> json) {
    final ticketJson = json['ticket'] as Map<String, dynamic>?;
    final adJson = json['accumulativeDiscount'] as Map<String, dynamic>?;
    final rcJson = json['redemptionCode'] as Map<String, dynamic>?;
    final ouJson = json['ownedUpgrade'] as Map<String, dynamic>?;

    // Supports both the current `valid` and the older `invalid` shapes.
    final bool invalid;
    final String? invalidReason;
    if (json.containsKey('valid')) {
      invalid = !(json['valid'] as bool? ?? true);
      invalidReason = json['validationMessage'] as String?;
    } else {
      invalid = json['invalid'] as bool? ?? false;
      invalidReason = json['invalidReason'] as String?;
    }

    return CartItemApiModel(
      id: json['id'] as String? ?? '',
      purchasableType: CartPurchasableType.fromString(
        json['purchasableType'] as String?,
      ),
      purchasableId: json['purchasableId'] as String? ?? '',
      addedAt: json['addedAt'] as String? ?? '',
      invalid: invalid,
      invalidReason: invalidReason,
      ticket: ticketJson != null
          ? CartTicketApiModel.fromJson(ticketJson)
          : null,
      finalPrice: _priceString(json['finalPrice']),
      accumulativeDiscount: adJson != null
          ? CartItemAccumulativeDiscountModel.fromJson(adJson)
          : null,
      redemptionCode: rcJson != null
          ? CartItemRedemptionCodeModel.fromJson(rcJson)
          : null,
      ownedUpgrade: ouJson != null
          ? CartOwnedUpgradeModel.fromJson(ouJson)
          : null,
    );
  }
}

// Cart
class CartApiModel {
  final String id;
  final int itemCount;
  final int invalidItemCount;
  final String subtotal;
  final String total;

  /// Savings from every discount source (the sum of the three totals below).
  final String discountTotal;

  /// Savings from each ticket's own active discount ("Ticket Discount").
  final String activeTicketDiscountTotal;

  /// Savings from redemption codes.
  final String redemptionCodeDiscountTotal;

  /// Savings from the cart-wide accumulative discount.
  final String accumulativeDiscountTotal;

  /// Cart-wide tier summary; null until a threshold is reached.
  final CartAccumulativeDiscountModel? accumulativeDiscount;

  /// Progress toward the next tier (present from the first eligible item).
  final CartAccumulativeProgressModel? accumulativeProgress;

  final String currency;
  final List<CartItemApiModel> items;

  const CartApiModel({
    required this.id,
    required this.itemCount,
    required this.invalidItemCount,
    required this.subtotal,
    required this.total,
    required this.discountTotal,
    required this.activeTicketDiscountTotal,
    required this.redemptionCodeDiscountTotal,
    required this.accumulativeDiscountTotal,
    this.accumulativeDiscount,
    this.accumulativeProgress,
    required this.currency,
    required this.items,
  });

  double get subtotalValue => double.tryParse(subtotal) ?? 0;

  factory CartApiModel.fromJson(Map<String, dynamic> json) {
    final adJson = json['accumulativeDiscount'] as Map<String, dynamic>?;
    final apJson = json['accumulativeProgress'] as Map<String, dynamic>?;
    return CartApiModel(
      id: json['id'] as String? ?? '',
      itemCount: _parseInt(json['itemCount']),
      invalidItemCount: _parseInt(json['invalidItemCount']),
      subtotal: _priceString(json['subtotal']),
      total: _priceString(json['total']),
      discountTotal: _priceString(json['discountTotal']),
      activeTicketDiscountTotal: _priceString(
        json['activeTicketDiscountTotal'],
      ),
      redemptionCodeDiscountTotal: _priceString(
        json['redemptionCodeDiscountTotal'],
      ),
      accumulativeDiscountTotal: _priceString(
        json['accumulativeDiscountTotal'],
      ),
      accumulativeDiscount: adJson != null
          ? CartAccumulativeDiscountModel.fromJson(adJson)
          : null,
      accumulativeProgress: apJson != null
          ? CartAccumulativeProgressModel.fromJson(apJson)
          : null,
      currency: json['currency'] as String? ?? 'EGP',
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => CartItemApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  static CartApiModel empty() => const CartApiModel(
    id: '',
    itemCount: 0,
    invalidItemCount: 0,
    subtotal: '0',
    total: '0',
    discountTotal: '0',
    activeTicketDiscountTotal: '0',
    redemptionCodeDiscountTotal: '0',
    accumulativeDiscountTotal: '0',
    accumulativeDiscount: null,
    accumulativeProgress: null,
    currency: 'EGP',
    items: [],
  );
}

// Add to cart request
class AddToCartRequest {
  final CartPurchasableType purchasableType;
  final String purchasableId;

  const AddToCartRequest({
    required this.purchasableType,
    required this.purchasableId,
  });

  Map<String, dynamic> toJson() => {
    'purchasableType': purchasableType.apiValue,
    'purchasableId': purchasableId,
  };
}

/// A redemption code applied to one cart item (tied to one ticket).
class CartItemRedemptionCodeModel {
  final String id;
  final String code;
  final String ticketId;
  final double discountPercentage;
  final String discountAmount;
  final String appliedAt;
  final String status;
  final String? message;

  const CartItemRedemptionCodeModel({
    required this.id,
    required this.code,
    required this.ticketId,
    required this.discountPercentage,
    required this.discountAmount,
    required this.appliedAt,
    required this.status,
    this.message,
  });

  double get discountAmountValue => double.tryParse(discountAmount) ?? 0;

  factory CartItemRedemptionCodeModel.fromJson(Map<String, dynamic> json) =>
      CartItemRedemptionCodeModel(
        id: json['id'] as String? ?? '',
        code: json['code'] as String? ?? '',
        ticketId: json['ticketId'] as String? ?? '',
        discountPercentage: _parseDouble(json['discountPercentage']),
        discountAmount: _priceString(json['discountAmount']),
        appliedAt: json['appliedAt'] as String? ?? '',
        status: json['status'] as String? ?? '',
        message: json['message'] as String?,
      );
}

/// The ticket a redemption code targets (CONFIRM_* responses); also used
/// for the cart ticket it would replace.
class CartTargetTicketModel {
  final String id;
  final String title;
  final String eventId;
  final String eventDayId;
  final String? ticketType;
  final String? eventDayDate;
  final String? imageUrl;
  final String? originalPrice;
  final String? priceAfterRedemption;

  /// Tier icon color of the target ticket.
  final String? iconColor;

  const CartTargetTicketModel({
    required this.id,
    required this.title,
    required this.eventId,
    required this.eventDayId,
    this.ticketType,
    this.eventDayDate,
    this.imageUrl,
    this.originalPrice,
    this.priceAfterRedemption,
    this.iconColor,
  });

  factory CartTargetTicketModel.fromJson(Map<String, dynamic> json) =>
      CartTargetTicketModel(
        id: (json['ticketId'] ?? json['id']) as String? ?? '',
        title: json['title'] as String? ?? '',
        eventId: json['eventId'] as String? ?? '',
        eventDayId: json['eventDayId'] as String? ?? '',
        ticketType: json['ticketType'] as String?,
        eventDayDate: json['eventDayDate'] as String?,
        imageUrl: resolveImageUrl(json['imageUrl']),
        originalPrice: json['originalPrice'] as String?,
        priceAfterRedemption: json['priceAfterRedemption'] as String?,
        iconColor: json['iconColor'] as String?,
      );
}

/// POST /cart/codes result. APPLIED / ALREADY_APPLIED need nothing more;
/// CONFIRM_* statuses need POST /cart/codes/confirm once the user agrees.
class ApplyRedemptionCodeResponse {
  final String status;
  final String message;
  final CartTargetTicketModel? targetTicket;

  /// The cart ticket a REPLACE_* confirmation would replace.
  final CartTargetTicketModel? currentCartTicket;

  final CartItemRedemptionCodeModel? appliedRedemptionCode;

  /// Owned-ticket upgrade preview (CONFIRM_REPLACE_OWNED_TICKET only, when
  /// [currentCartTicket] is null).
  final CartOwnedUpgradeModel? ownedUpgradePreview;

  final CartApiModel cart;

  bool get isApplied => status == 'APPLIED';
  bool get isAlreadyApplied => status == 'ALREADY_APPLIED';
  bool get isConfirmAddTicket => status == 'CONFIRM_ADD_TICKET';
  bool get isConfirmReplaceCartTicket =>
      status == 'CONFIRM_REPLACE_CART_TICKET';
  bool get isConfirmReplaceOwnedTicket =>
      status == 'CONFIRM_REPLACE_OWNED_TICKET';

  /// True for CONFIRM_* statuses: validated, but not applied yet.
  bool get requiresConfirmation =>
      isConfirmAddTicket ||
      isConfirmReplaceCartTicket ||
      isConfirmReplaceOwnedTicket;

  const ApplyRedemptionCodeResponse({
    required this.status,
    required this.message,
    this.targetTicket,
    this.currentCartTicket,
    this.appliedRedemptionCode,
    this.ownedUpgradePreview,
    required this.cart,
  });

  factory ApplyRedemptionCodeResponse.fromJson(Map<String, dynamic> json) {
    final targetJson = json['targetTicket'] as Map<String, dynamic>?;
    final currentJson = json['currentCartTicket'] as Map<String, dynamic>?;
    final appliedJson = json['appliedRedemptionCode'] as Map<String, dynamic>?;
    final ownedPreviewJson =
        json['ownedUpgradePreview'] as Map<String, dynamic>?;
    final cartJson = json['cart'] as Map<String, dynamic>;
    return ApplyRedemptionCodeResponse(
      status: json['status'] as String? ?? '',
      message: json['message'] as String? ?? '',
      targetTicket: targetJson != null
          ? CartTargetTicketModel.fromJson(targetJson)
          : null,
      currentCartTicket: currentJson != null
          ? CartTargetTicketModel.fromJson(currentJson)
          : null,
      appliedRedemptionCode: appliedJson != null
          ? CartItemRedemptionCodeModel.fromJson(appliedJson)
          : null,
      ownedUpgradePreview: ownedPreviewJson != null
          ? CartOwnedUpgradeModel.fromJson(ownedPreviewJson)
          : null,
      cart: CartApiModel.fromJson(cartJson),
    );
  }
}
