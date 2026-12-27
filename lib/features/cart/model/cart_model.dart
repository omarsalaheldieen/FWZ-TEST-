import 'package:fwz/core/utils/amount_format.dart';
import 'package:fwz/core/utils/hex_color.dart';

/// Percentage for display: 30.0 → "30", 7.5 → "7.5".
String formatCartPercent(num value) {
  final d = value.toDouble();
  return formatAmount(d, decimals: 1);
}

// Redeemed item
/// Set on a redeemed item whose code replaced a ticket the user already
/// owned; the owned ticket's price is credited toward the new one.
class CartOwnedUpgradeInfo {
  final String sourceTicketTitle;
  final String sourceTicketType;

  /// The owned ticket's price, credited toward the new one ("Owned Ticket").
  final String sourceOriginalPrice;

  /// Payable after the owned-ticket credit and the code discount.
  final String payable;

  const CartOwnedUpgradeInfo({
    required this.sourceTicketTitle,
    required this.sourceTicketType,
    required this.sourceOriginalPrice,
    required this.payable,
  });

  double get sourceOriginalPriceValue =>
      double.tryParse(sourceOriginalPrice) ?? 0;
  double get payableValue => double.tryParse(payable) ?? 0;
}

/// POST /cart/codes 422: the code's ticket can't replace an owned ticket.
/// Told apart from "already own it" by [ownedTicketId] (check it first).
class CartCannotReplaceInfo {
  final String ownedUserTicketId;
  final String ownedTicketId;
  final String targetTicketId;

  const CartCannotReplaceInfo({
    required this.ownedUserTicketId,
    required this.ownedTicketId,
    required this.targetTicketId,
  });
}

/// One cart item with a redemption code applied ("N REDEEMED" section),
/// one per discounted slot at its discounted `finalPrice`.
class CartRedeemedItemModel {
  /// The specific cart item ID (UUID) that holds the redemption code.
  final String cartItemId;
  final String purchasableId;
  final String title;
  final String tierName;
  final String tierIconColor;
  final String? coverImageUrl;

  /// Ticket logo (preferred over [coverImageUrl] by the card).
  final String? logoUrl;

  /// Effective price WITHOUT the code (what you'd normally pay per unit).
  final String effectivePrice;

  /// Price AFTER the code for this specific item slot.
  final String finalPrice;

  /// Redemption code info — always non-null for redeemed items.
  final CartItemRedemptionInfo redemptionCode;

  /// Set when this code replaced an owned ticket.
  final CartOwnedUpgradeInfo? ownedUpgrade;

  const CartRedeemedItemModel({
    required this.cartItemId,
    required this.purchasableId,
    required this.title,
    required this.tierName,
    required this.tierIconColor,
    this.coverImageUrl,
    this.logoUrl,
    required this.effectivePrice,
    required this.finalPrice,
    required this.redemptionCode,
    this.ownedUpgrade,
  });

  double get effectivePriceValue => double.tryParse(effectivePrice) ?? 0;
  double get finalPriceValue => double.tryParse(finalPrice) ?? 0;
}

/// A redemption code on one cart item: a "{code} · X% off" badge with the
/// pre-code price struck through. Separate from the ticket's activeDiscount.
class CartItemRedemptionInfo {
  final String code;
  final double discountPercentage;

  /// Amount saved by the redemption code on this one item, raw string.
  final String discountAmount;

  const CartItemRedemptionInfo({
    required this.code,
    required this.discountPercentage,
    required this.discountAmount,
  });

  double get discountAmountValue => double.tryParse(discountAmount) ?? 0;
}

/// One cart line (all cart items for the same purchasable).
class CartItemModel {
  final String cartItemId;
  final List<String> cartItemIds;
  final String purchasableId;
  final String purchasableType;

  final String title;
  final String tierName;
  final String tierIconColor;
  final String? coverImageUrl;

  /// Ticket logo (preferred over [coverImageUrl] by the card).
  final String? logoUrl;

  /// Price per single unit (effective, after discount) — raw string.
  final String unitPrice;

  /// Unit price after all discounts (GET /cart `finalPrice`); null only for
  /// optimistic rows not yet synced.
  final String? finalUnitPrice;

  /// Original (pre-discount) price per unit — null = no discount.
  final String? originalUnitPrice;

  /// Ticket discount percentage (e.g. 7.5); null = no discount.
  final double? discountPercentage;

  /// The cart-wide tiered discount applies to this item (can be true with
  /// no ticket discount of its own).
  final bool hasAccumulativeDiscount;

  /// Server-confirmed group total, kept during optimistic updates so the
  /// price never flickers; null for never-synced rows.
  final String? serverGroupFinalTotal;

  /// Redemption code on this item (separate from [hasDiscount]).
  final CartItemRedemptionInfo? redemptionCode;

  final List<CartItemSponsor> sponsors;
  final bool invalid;
  final String? invalidReason;

  const CartItemModel({
    required this.cartItemId,
    required this.cartItemIds,
    required this.purchasableId,
    required this.purchasableType,
    required this.title,
    required this.tierName,
    required this.tierIconColor,
    this.coverImageUrl,
    this.logoUrl,
    required this.unitPrice,
    this.finalUnitPrice,
    this.originalUnitPrice,
    this.discountPercentage,
    this.hasAccumulativeDiscount = false,
    this.serverGroupFinalTotal,
    this.redemptionCode,
    this.sponsors = const [],
    this.invalid = false,
    this.invalidReason,
  });

  int get quantity => cartItemIds.length;

  /// Numeric unit price — only for arithmetic / analytics.
  double get unitPriceValue => double.tryParse(unitPrice) ?? 0;

  /// Numeric unit price AFTER all discounts (ticket-level + accumulative).
  /// Falls back to [unitPriceValue] when [finalUnitPrice] isn't set.
  double get finalUnitPriceValue =>
      double.tryParse(finalUnitPrice ?? '') ?? unitPriceValue;

  /// Line total after all discounts; uses [serverGroupFinalTotal] when set.
  String get totalFinalPrice {
    if (serverGroupFinalTotal != null) return serverGroupFinalTotal!;
    final total = finalUnitPriceValue * quantity;
    return formatAmount(total);
  }

  /// Numeric original unit price — only for arithmetic / analytics.
  double? get originalUnitPriceValue =>
      originalUnitPrice != null ? double.tryParse(originalUnitPrice!) : null;

  /// Has a per-ticket discount (not the cart-wide one; see
  /// [showPriceComparison]).
  bool get hasDiscount =>
      originalUnitPrice != null && discountPercentage != null;

  /// Show original vs final price: per-ticket or cart-wide discount.
  bool get showPriceComparison =>
      originalUnitPrice != null && (hasDiscount || hasAccumulativeDiscount);

  /// True when a redemption code is applied to this specific cart item.
  /// Independent of [hasDiscount] — both can be present simultaneously.
  bool get hasRedemptionCode => redemptionCode != null;

  /// Original (pre-discount) line total (unit × quantity), or null when
  /// there's no discount. Same shape as [totalPrice].
  String? get originalTotalPrice {
    final unitOriginal = originalUnitPriceValue;
    if (unitOriginal == null) return null;
    final total = unitOriginal * quantity;
    return formatAmount(total);
  }

  /// Display-ready unit price string e.g. "299".
  String get displayUnitPrice {
    final d = double.tryParse(unitPrice);
    if (d == null) return unitPrice;
    return formatAmount(d);
  }

  /// Total price string for this line (unit × quantity).
  String get totalPrice {
    final total = unitPriceValue * quantity;
    return formatAmount(total);
  }

  /// Numeric total — only for arithmetic / analytics.
  double get totalPriceValue => unitPriceValue * quantity;

  String get idToRemove => cartItemIds.last;

  CartItemModel withOneRemoved() {
    final newIds = List<String>.from(cartItemIds)..removeLast();
    return CartItemModel(
      cartItemId: newIds.isNotEmpty ? newIds.first : cartItemId,
      cartItemIds: newIds,
      purchasableId: purchasableId,
      purchasableType: purchasableType,
      title: title,
      tierName: tierName,
      tierIconColor: tierIconColor,
      coverImageUrl: coverImageUrl,
      logoUrl: logoUrl,
      unitPrice: unitPrice,
      finalUnitPrice: finalUnitPrice,
      originalUnitPrice: originalUnitPrice,
      discountPercentage: discountPercentage,
      hasAccumulativeDiscount: hasAccumulativeDiscount,
      serverGroupFinalTotal: serverGroupFinalTotal,
      redemptionCode: redemptionCode,
      sponsors: sponsors,
      invalid: invalid,
      invalidReason: invalidReason,
    );
  }

  /// Returns a copy with the given fields overridden, all others preserved.
  CartItemModel copyWith({
    List<String>? cartItemIds,
    bool? invalid,
    String? invalidReason,
  }) {
    final ids = cartItemIds ?? this.cartItemIds;
    return CartItemModel(
      cartItemId: ids.isNotEmpty ? ids.first : cartItemId,
      cartItemIds: ids,
      purchasableId: purchasableId,
      purchasableType: purchasableType,
      title: title,
      tierName: tierName,
      tierIconColor: tierIconColor,
      coverImageUrl: coverImageUrl,
      logoUrl: logoUrl,
      unitPrice: unitPrice,
      finalUnitPrice: finalUnitPrice,
      originalUnitPrice: originalUnitPrice,
      discountPercentage: discountPercentage,
      hasAccumulativeDiscount: hasAccumulativeDiscount,
      serverGroupFinalTotal: serverGroupFinalTotal,
      redemptionCode: redemptionCode,
      sponsors: sponsors,
      invalid: invalid ?? this.invalid,
      invalidReason: invalidReason ?? this.invalidReason,
    );
  }

  /// Converts this item to the full "Unavailable Ticket" placeholder form.
  CartItemModel toUnavailablePlaceholder({required String invalidReason}) {
    return CartItemModel(
      cartItemId: cartItemId,
      cartItemIds: cartItemIds,
      purchasableId: purchasableId,
      purchasableType: purchasableType,
      title: '',
      tierName: '',
      tierIconColor: kTierFallbackHex,
      coverImageUrl: null,
      logoUrl: null,
      unitPrice: '0',
      // Redemption code cleared — placeholder row has no meaningful price data.
      redemptionCode: null,
      sponsors: const [],
      invalid: true,
      invalidReason: invalidReason,
    );
  }
}

// Sponsor logo inside a cart item
class CartItemSponsor {
  final String id;
  final String name;
  final String? logoDark;
  final String? logoLight;
  final String? logoColoredDark;
  final String? logoColoredLight;

  const CartItemSponsor({
    required this.id,
    required this.name,
    this.logoDark,
    this.logoLight,
    this.logoColoredDark,
    this.logoColoredLight,
  });

  String? logoUrl(bool isDark) {
    if (isDark) {
      return logoColoredDark ?? logoDark ?? logoColoredLight ?? logoLight;
    } else {
      return logoColoredLight ?? logoLight ?? logoColoredDark ?? logoDark;
    }
  }
}

/// Cart-wide tiered discount progress; drives CartDiscountProgressBanner.
class CartAccumulativeDiscountInfo {
  final int eligibleItemCount;
  final int targetTicketCount;
  final double maxDiscountPercentage;

  /// Percentage already earned (0 before the first tier), from the server.
  final double currentPercentage;

  /// Percentage unlocked by one more eligible ticket, from the server.
  final double nextPercentage;

  const CartAccumulativeDiscountInfo({
    required this.eligibleItemCount,
    required this.targetTicketCount,
    required this.maxDiscountPercentage,
    required this.currentPercentage,
    required this.nextPercentage,
  });

  /// True once the achieved tier is already the best one available.
  bool get isMaxTier => currentPercentage >= maxDiscountPercentage;

  /// Fill fraction toward [targetTicketCount] (eligible / target, clamped;
  /// 1 of 2 sits midway between the ticks). Full when the target is ≤ 0.
  double get progress => targetTicketCount <= 0
      ? 1.0
      : (eligibleItemCount / targetTicketCount).clamp(0.0, 1.0);

  /// Reconstructs the full per-ticket-count discount scale.
  List<double> get tierBreakpointPercentages => List.generate(
    targetTicketCount < 1 ? 1 : targetTicketCount,
    (i) => targetTicketCount <= 1
        ? maxDiscountPercentage
        : maxDiscountPercentage * i / (targetTicketCount - 1),
  );

  /// [nextPercentage], or null once at the max tier.
  double? get nextTierPercentage => isMaxTier ? null : nextPercentage;
}

/// Cart UI model. Prices stay Strings; parse only for math/analytics.
class CartModel {
  final List<CartItemModel> items;
  final List<CartRedeemedItemModel> redeemedItems;

  /// Raw `subtotal` from `GET /cart` — trusted directly for the "Subtotal"
  /// breakdown line.
  final String subtotal;

  /// Raw `total` from `GET /cart` — the amount actually charged, after every
  /// discount source.
  final String total;

  /// Total combined savings across ALL discount sources.
  final String discountTotal;

  /// Savings from each ticket's own promotional `activeDiscount`.
  final String activeTicketDiscountTotal;

  /// Savings from a redeemed discount code.
  final String redemptionCodeDiscountTotal;

  /// Savings from the cart-wide tiered `accumulativeDiscount`.
  final String accumulativeDiscountTotal;

  /// Tiered-discount progress (from the first eligible item); drives only
  /// CartDiscountProgressBanner. Null when nothing is eligible.
  final CartAccumulativeDiscountInfo? accumulativeProgress;

  final String currency;

  const CartModel({
    required this.items,
    this.redeemedItems = const [],
    required this.subtotal,
    required this.total,
    required this.discountTotal,
    required this.activeTicketDiscountTotal,
    required this.redemptionCodeDiscountTotal,
    required this.accumulativeDiscountTotal,
    this.accumulativeProgress,
    required this.currency,
  });

  bool get isEmpty => items.isEmpty && redeemedItems.isEmpty;

  /// Total units across all sections, including redeemed slots.
  /// Used for the cart header label and the nav-bar badge.
  int get itemCount =>
      items.fold(0, (sum, i) => sum + i.quantity) + redeemedItems.length;
  int get groupCount => items.length;

  /// Numeric subtotal — only for arithmetic / analytics.
  double get subtotalValue => double.tryParse(subtotal) ?? 0;

  /// Numeric total — only for arithmetic / analytics.
  double get totalValue => double.tryParse(total) ?? 0;

  /// Numeric combined discount.
  double get discountTotalValue => double.tryParse(discountTotal) ?? 0;

  /// Numeric ticket-discount total.
  double get activeTicketDiscountTotalValue =>
      double.tryParse(activeTicketDiscountTotal) ?? 0;

  /// Numeric redemption-code-discount total.
  double get redemptionCodeDiscountTotalValue =>
      double.tryParse(redemptionCodeDiscountTotal) ?? 0;

  /// Numeric cart-wide-discount total.
  double get accumulativeDiscountTotalValue =>
      double.tryParse(accumulativeDiscountTotal) ?? 0;

  /// Display-ready subtotal string e.g. "3200".
  String get displaySubtotal {
    final d = subtotalValue;
    return formatAmount(d);
  }

  /// Display-ready total string e.g. "1920".
  String get displayTotal {
    final d = totalValue;
    return formatAmount(d);
  }

  /// Display-ready RAW combined-discount string.
  String get displayDiscount {
    final d = discountTotalValue;
    return formatAmount(d);
  }

  /// Display-ready ticket-discount string e.g. "800".
  String get displayTicketDiscount {
    final d = activeTicketDiscountTotalValue;
    return formatAmount(d);
  }

  /// True when at least one item has an active per-ticket discount, so the
  /// "Ticket Discount" line should render.
  bool get hasTicketDiscount => activeTicketDiscountTotalValue > 0.001;

  /// Display-ready redemption-code discount string e.g. "300". Used in
  /// `CartOrderSummary`'s "Code Discount" breakdown line.
  String get displayRedemptionCodeDiscount {
    final d = redemptionCodeDiscountTotalValue;
    return formatAmount(d);
  }

  /// True when a redemption code discount is active, so the "Code Discount"
  /// line should render in `CartOrderSummary`.
  bool get hasRedemptionDiscount => redemptionCodeDiscountTotalValue > 0.001;

  /// Sum of the owned-ticket credits ("Owned Ticket" line in the summary).
  double get ownedUpgradeTotalValue => redeemedItems.fold<double>(
    0,
    (sum, item) => sum + (item.ownedUpgrade?.sourceOriginalPriceValue ?? 0),
  );

  /// True when at least one redeemed item in this cart is an owned-ticket
  /// upgrade, so the "Owned Ticket" line should render.
  bool get hasOwnedUpgrade => ownedUpgradeTotalValue > 0.001;

  /// Display-ready owned-ticket total string e.g. "250".
  String get displayOwnedUpgradeTotal {
    final d = ownedUpgradeTotalValue;
    return formatAmount(d);
  }

  /// The applied code (e.g. "CF65WLE") from the first item carrying one;
  /// null when none.
  String? get appliedCode {
    for (final item in items) {
      if (item.redemptionCode != null) return item.redemptionCode!.code;
    }
    return null;
  }

  /// Display-ready cart-wide discount string e.g. "480".
  String get displayCartWideDiscount {
    final d = accumulativeDiscountTotalValue;
    return formatAmount(d);
  }

  /// True when there's a non-zero cart-wide accumulative discount.
  bool get hasDiscount => accumulativeDiscountTotalValue > 0.001;

  static CartModel empty() => const CartModel(
    items: [],
    subtotal: '0',
    total: '0',
    discountTotal: '0',
    activeTicketDiscountTotal: '0',
    redemptionCodeDiscountTotal: '0',
    accumulativeDiscountTotal: '0',
    accumulativeProgress: null,
    currency: 'EGP',
  );
}
