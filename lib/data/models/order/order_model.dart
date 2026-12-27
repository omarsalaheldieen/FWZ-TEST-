import 'package:fwz/core/utils/amount_format.dart';
import 'package:fwz/core/utils/hex_color.dart';
import 'package:fwz/core/utils/ticket_date_format.dart';
import 'package:fwz/data/models/common/page_meta.dart';
import 'package:fwz/l10n/app_localizations.dart';

// Price helper
String _p(dynamic v) {
  if (v == null) return '0';
  if (v is String) return v;
  if (v is num) return v.toString();
  return '0';
}

/// GET /orders/me row (My Orders list).
class OrderSummaryModel {
  final String id;
  final String orderNumber;
  final String eventId;
  final String
  status; // AWAITING_PAYMENT | FULFILLED | EXPIRED | CANCELLED | PAID
  final String total;
  final String currency;
  final String placedAt;
  final String? paidAt;
  final String? fulfilledAt;
  final int itemCount;
  final int transactionCount;

  const OrderSummaryModel({
    required this.id,
    required this.orderNumber,
    required this.eventId,
    required this.status,
    required this.total,
    required this.currency,
    required this.placedAt,
    this.paidAt,
    this.fulfilledAt,
    required this.itemCount,
    required this.transactionCount,
  });

  bool get isFulfilled => status == 'FULFILLED';
  bool get isExpired => status == 'EXPIRED';
  bool get isCancelled => status == 'CANCELLED';
  bool get isAwaiting => status == 'AWAITING_PAYMENT';
  bool get isPaid => status == 'PAID';
  bool get isPaymentFailed => status == 'PAYMENT_FAILED';
  bool get isPending => status == 'PENDING';

  String get formattedTotal {
    final d = double.tryParse(total);
    if (d == null) return '$currency $total';
    final fmt = formatAmount(d);
    return '$currency $fmt';
  }

  /// [placedAt] as a short date in [locale].
  String formattedDate(String locale) {
    try {
      final dt = DateTime.parse(placedAt).toLocal();
      return formatLocalizedDate(dt, locale);
    } catch (_) {
      return placedAt;
    }
  }

  factory OrderSummaryModel.fromJson(Map<String, dynamic> json) {
    return OrderSummaryModel(
      id: json['id'] as String,
      orderNumber: json['orderNumber'] as String? ?? '',
      eventId: json['eventId'] as String? ?? '',
      status: json['status'] as String? ?? '',
      total: _p(json['total']),
      currency: json['currency'] as String? ?? 'EGP',
      placedAt: json['placedAt'] as String? ?? '',
      paidAt: json['paidAt'] as String?,
      fulfilledAt: json['fulfilledAt'] as String?,
      itemCount: (json['itemCount'] as num?)?.toInt() ?? 0,
      transactionCount: (json['transactionCount'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Full parsed response from GET /orders/me.
class OrderListResponse {
  final List<OrderSummaryModel> orders;
  final PageMeta meta;

  const OrderListResponse({required this.orders, required this.meta});

  factory OrderListResponse.fromJson(Map<String, dynamic> json) {
    return OrderListResponse(
      orders: (json['data'] as List<dynamic>? ?? [])
          .map((e) => OrderSummaryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      meta: PageMeta.fromJson(
        json['meta'] as Map<String, dynamic>? ?? {},
        defaultLimit: 100,
      ),
    );
  }
}

// GET /orders/me/:id
/// One snapshot.discounts[] entry (ACCUMULATIVE_DISCOUNT, REDEMPTION_CODE
/// or TICKET_DISCOUNT).
class OrderItemDiscount {
  final String source;
  final String amount;
  final String percentage;
  final String baseAmount;

  // ACCUMULATIVE_DISCOUNT specific
  final String? tierLabel; // e.g. "2/5 tickets"
  final String? accumulativeDiscountId;
  final String? maxDiscountPercentage;

  // TICKET_DISCOUNT specific
  final String? bannerText;
  final String? ticketDiscountId;

  // REDEMPTION_CODE specific
  final String? code; // e.g. "YE87YU2"
  final String? redemptionCodeId;

  const OrderItemDiscount({
    required this.source,
    required this.amount,
    required this.percentage,
    required this.baseAmount,
    this.tierLabel,
    this.accumulativeDiscountId,
    this.maxDiscountPercentage,
    this.bannerText,
    this.ticketDiscountId,
    this.code,
    this.redemptionCodeId,
  });

  bool get isAccumulative => source == 'ACCUMULATIVE_DISCOUNT';
  bool get isRedemptionCode => source == 'REDEMPTION_CODE';
  bool get isTicketDiscount => source == 'TICKET_DISCOUNT';

  /// Tag text below the discount pill, e.g. "Accumulative 10% −EGP 50" or
  /// "YE87YU2 · 20% −EGP 70" (TICKET_DISCOUNT entries are filtered first).
  String detailLabel(String currency) {
    final amt = double.tryParse(amount) ?? 0;
    final amtStr = formatAmount(amt);
    if (isAccumulative) {
      return 'Accumulative $percentage% −$currency $amtStr';
    } else if (isRedemptionCode && code != null) {
      return '$code · $percentage% −$currency $amtStr';
    }
    return '$percentage% −$currency $amtStr';
  }

  factory OrderItemDiscount.fromJson(Map<String, dynamic> json) {
    return OrderItemDiscount(
      source: json['source'] as String? ?? '',
      amount: _p(json['amount']),
      percentage: _p(json['percentage']),
      baseAmount: _p(json['baseAmount']),
      tierLabel: json['tierLabel'] as String?,
      accumulativeDiscountId: json['accumulativeDiscountId'] as String?,
      maxDiscountPercentage: json['maxDiscountPercentage'] as String?,
      bannerText: json['bannerText'] as String?,
      ticketDiscountId: json['ticketDiscountId'] as String?,
      code: json['code'] as String?,
      redemptionCodeId: json['redemptionCodeId'] as String?,
    );
  }
}

/// snapshot.switch: set only for a ticket switch/upgrade item.
class OrderItemTicketSwitch {
  final String switchType;
  final String currency;
  final String sourceTicketId;
  final String sourceUserTicketId;
  final String targetTicketId;
  final String oldTicketPrice;
  final String newTicketPrice;
  final String priceDifference;

  const OrderItemTicketSwitch({
    required this.switchType,
    required this.currency,
    required this.sourceTicketId,
    required this.sourceUserTicketId,
    required this.targetTicketId,
    required this.oldTicketPrice,
    required this.newTicketPrice,
    required this.priceDifference,
  });

  bool get isPaidUpgrade => switchType == 'PAID_UPGRADE';

  /// The owned ticket's value: the credit applied toward this upgrade.
  double get oldTicketPriceValue => double.tryParse(oldTicketPrice) ?? 0;

  /// The new ticket's full value (item prices hold only the difference).
  double get newTicketPriceValue => double.tryParse(newTicketPrice) ?? 0;

  factory OrderItemTicketSwitch.fromJson(Map<String, dynamic> json) {
    return OrderItemTicketSwitch(
      switchType: json['switchType'] as String? ?? '',
      currency: json['currency'] as String? ?? 'EGP',
      sourceTicketId: json['sourceTicketId'] as String? ?? '',
      sourceUserTicketId: json['sourceUserTicketId'] as String? ?? '',
      targetTicketId: json['targetTicketId'] as String? ?? '',
      oldTicketPrice: _p(json['oldTicketPrice']),
      newTicketPrice: _p(json['newTicketPrice']),
      priceDifference: _p(json['priceDifference']),
    );
  }
}

/// Single item within an order (one purchasable + snapshot).
class OrderDetailItem {
  final String id;
  final String purchasableType;
  final String purchasableId;
  final String? redemptionCodeId;
  final String originalUnitPrice;
  final String effectiveUnitPrice;
  final String itemDiscountAmount;
  final String itemDiscountSource;

  // Snapshot fields
  final String eventId;
  final String eventTitle;
  final String ticketTitle;
  final String ticketTypeTitle;
  final String ticketTypeIconColor;
  final String? ticketCoverImage;
  final String eventDayId;
  final String eventDayTitle;
  final String eventDayDate;
  final String eventDayStartTime;

  /// Parsed from snapshot.discounts[].
  final List<OrderItemDiscount> discounts;

  /// Parsed from snapshot.switch; null unless this is a switch/upgrade.
  final OrderItemTicketSwitch? ticketSwitch;

  const OrderDetailItem({
    required this.id,
    required this.purchasableType,
    required this.purchasableId,
    this.redemptionCodeId,
    required this.originalUnitPrice,
    required this.effectiveUnitPrice,
    required this.itemDiscountAmount,
    required this.itemDiscountSource,
    required this.eventId,
    required this.eventTitle,
    required this.ticketTitle,
    required this.ticketTypeTitle,
    required this.ticketTypeIconColor,
    this.ticketCoverImage,
    required this.eventDayId,
    required this.eventDayTitle,
    required this.eventDayDate,
    required this.eventDayStartTime,
    this.discounts = const [],
    this.ticketSwitch,
  });

  bool get hasDiscount => (double.tryParse(itemDiscountAmount) ?? 0) > 0;
  bool get hasPriceDiff => originalUnitPrice != effectiveUnitPrice;

  /// True when this item is a PAID ticket switch/upgrade — gates the
  /// owned-ticket-aware subtotal/credit math on `OrderDetailModel`.
  bool get isPaidUpgrade => ticketSwitch?.isPaidUpgrade == true;

  /// Pill label — "20% off" — only shown when a TICKET_DISCOUNT exists.
  /// Pure ACCUMULATIVE_DISCOUNT / REDEMPTION_CODE items return null (no pill).
  String? discountLabel(AppLocalizations l10n) {
    final ticketDiscount = discounts
        .where((d) => d.isTicketDiscount)
        .firstOrNull;
    if (ticketDiscount == null) return null;
    final pct = ticketDiscount.percentage;
    if (pct.isEmpty || pct == '0') return null;
    final d = double.tryParse(pct) ?? 0;
    final s = formatAmount(d, decimals: 1);
    return l10n.cartDiscountBadge(s);
  }

  String formattedEffectivePrice(String currency) {
    final d = double.tryParse(effectiveUnitPrice);
    if (d == null) return '$currency $effectiveUnitPrice';
    final fmt = formatAmount(d);
    return '$currency $fmt';
  }

  /// "Day title · date" in [locale]; either part alone when one is missing.
  String dayLabel(String locale) {
    if (eventDayTitle.isNotEmpty && eventDayDate.isNotEmpty) {
      return '$eventDayTitle · ${_fmtDate(eventDayDate, locale)}';
    }
    if (eventDayDate.isNotEmpty) return _fmtDate(eventDayDate, locale);
    return eventDayTitle;
  }

  String _fmtDate(String raw, String locale) {
    try {
      final dt = DateTime.parse(raw);
      return formatLocalizedDate(dt, locale);
    } catch (_) {
      return raw;
    }
  }

  factory OrderDetailItem.fromJson(Map<String, dynamic> json) {
    final snap = json['snapshot'] as Map<String, dynamic>? ?? {};
    final rawDiscounts = snap['discounts'] as List<dynamic>? ?? [];
    final switchJson = snap['switch'] as Map<String, dynamic>?;
    return OrderDetailItem(
      id: json['id'] as String,
      purchasableType: json['purchasableType'] as String? ?? '',
      purchasableId: json['purchasableId'] as String? ?? '',
      redemptionCodeId: json['redemptionCodeId'] as String?,
      originalUnitPrice: _p(json['originalUnitPrice']),
      effectiveUnitPrice: _p(json['effectiveUnitPrice']),
      itemDiscountAmount: _p(json['itemDiscountAmount']),
      itemDiscountSource: json['itemDiscountSource'] as String? ?? '',
      eventId: snap['eventId'] as String? ?? '',
      eventTitle: snap['eventTitle'] as String? ?? '',
      ticketTitle: snap['ticketTitle'] as String? ?? '',
      ticketTypeTitle: snap['ticketTypeTitle'] as String? ?? '',
      ticketTypeIconColor:
          snap['ticketTypeIconColor'] as String? ?? kTierFallbackHex,
      ticketCoverImage: snap['ticketCoverImage'] as String?,
      eventDayId: snap['eventDayId'] as String? ?? '',
      eventDayTitle: snap['eventDayTitle'] as String? ?? '',
      eventDayDate: snap['eventDayDate'] as String? ?? '',
      eventDayStartTime: snap['eventDayStartTime'] as String? ?? '',
      discounts: rawDiscounts
          .map((e) => OrderItemDiscount.fromJson(e as Map<String, dynamic>))
          .toList(),
      ticketSwitch: switchJson != null
          ? OrderItemTicketSwitch.fromJson(switchJson)
          : null,
    );
  }
}

/// Transaction within an order.
class OrderTransaction {
  final String id;
  final String orderId;
  final String provider;
  final String status;
  final String providerTransactionRef;
  final String amount;
  final String currency;
  final String paymentMethodDisplay;
  final String? failureCode;
  final String? failureMessage;
  final String? initiatedAt;
  final String? completedAt;
  final String? receiptUrl;

  const OrderTransaction({
    required this.id,
    required this.orderId,
    required this.provider,
    required this.status,
    required this.providerTransactionRef,
    required this.amount,
    required this.currency,
    required this.paymentMethodDisplay,
    this.failureCode,
    this.failureMessage,
    this.initiatedAt,
    this.completedAt,
    this.receiptUrl,
  });

  bool get isSucceeded => status == 'SUCCEEDED';

  factory OrderTransaction.fromJson(Map<String, dynamic> json) {
    return OrderTransaction(
      id: json['id'] as String,
      orderId: json['orderId'] as String? ?? '',
      provider: json['provider'] as String? ?? '',
      status: json['status'] as String? ?? '',
      providerTransactionRef: json['providerTransactionRef'] as String? ?? '',
      amount: _p(json['amount']),
      currency: json['currency'] as String? ?? 'EGP',
      paymentMethodDisplay: json['paymentMethodDisplay'] as String? ?? '',
      failureCode: json['failureCode'] as String?,
      failureMessage: json['failureMessage'] as String?,
      initiatedAt: json['initiatedAt'] as String?,
      completedAt: json['completedAt'] as String?,
      receiptUrl: json['receiptUrl'] as String?,
    );
  }
}

/// Full order detail from GET /orders/me/:id.
class OrderDetailModel {
  final String id;
  final String orderNumber;
  final String eventId;
  final String customerUserId;
  final String status;
  final String subtotal;
  final String discountTotal;
  final String activeTicketDiscountTotal;
  final String redemptionCodeDiscountTotal;
  final String accumulativeDiscountTotal;
  final String serviceFee;
  final String processingFee;
  final String total;
  final String currency;
  final String placedAt;
  final String? paidAt;
  final String? fulfilledAt;
  final String? cancelledAt;
  final String? reservationExpiresAt;
  final List<OrderDetailItem> items;
  final List<OrderTransaction> transactions;

  const OrderDetailModel({
    required this.id,
    required this.orderNumber,
    required this.eventId,
    required this.customerUserId,
    required this.status,
    required this.subtotal,
    required this.discountTotal,
    required this.activeTicketDiscountTotal,
    required this.redemptionCodeDiscountTotal,
    required this.accumulativeDiscountTotal,
    required this.serviceFee,
    required this.processingFee,
    required this.total,
    required this.currency,
    required this.placedAt,
    this.paidAt,
    this.fulfilledAt,
    this.cancelledAt,
    this.reservationExpiresAt,
    required this.items,
    required this.transactions,
  });

  // Status
  bool get isFulfilled => status == 'FULFILLED';
  bool get isExpired => status == 'EXPIRED';
  bool get isCancelled => status == 'CANCELLED';
  bool get isAwaiting => status == 'AWAITING_PAYMENT';
  bool get isPaid => status == 'PAID';
  bool get isPaymentFailed => status == 'PAYMENT_FAILED';
  bool get isPending => status == 'PENDING';

  // Discount flags
  bool get hasDiscount => (double.tryParse(discountTotal) ?? 0) > 0;
  bool get hasTicketDiscount =>
      (double.tryParse(activeTicketDiscountTotal) ?? 0) > 0;
  bool get hasRedemptionDiscount =>
      (double.tryParse(redemptionCodeDiscountTotal) ?? 0) > 0;
  bool get hasAccumulativeDiscount =>
      (double.tryParse(accumulativeDiscountTotal) ?? 0) > 0;

  bool get hasServiceFee => (double.tryParse(serviceFee) ?? 0) > 0;
  bool get hasProcessingFee => (double.tryParse(processingFee) ?? 0) > 0;

  /// Total owned-ticket credit across paid-upgrade items (0 if none).
  double get ownedUpgradeTotalValue => items.fold<double>(
    0,
    (sum, item) =>
        sum + (item.isPaidUpgrade ? item.ticketSwitch!.oldTicketPriceValue : 0),
  );
  bool get hasOwnedUpgrade => ownedUpgradeTotalValue > 0.001;

  double get totalValue => double.tryParse(total) ?? 0;

  // Formatters
  String _fmt(String amount) {
    final d = double.tryParse(amount);
    if (d == null) return '$currency $amount';
    final s = formatAmount(d);
    return '$currency $s';
  }

  String get formattedTotal => _fmt(total);
  String get formattedSubtotal => _fmt(subtotal);
  String get formattedDiscount => _fmt(discountTotal);
  String get formattedTicketDiscount => _fmt(activeTicketDiscountTotal);
  String get formattedRedemptionDiscount => _fmt(redemptionCodeDiscountTotal);
  String get formattedAccumulativeDiscount => _fmt(accumulativeDiscountTotal);
  String get formattedServiceFee => _fmt(serviceFee);
  String get formattedProcessingFee => _fmt(processingFee);

  /// Display-ready owned-ticket total string, same `_fmt` currency
  /// prefix every other breakdown line uses.
  String get formattedOwnedUpgradeTotal =>
      _fmt(ownedUpgradeTotalValue.toString());

  /// Sum of original unit prices; a paid upgrade counts the new ticket's full
  /// price, so subtotal minus the owned-ticket credit equals the total.
  double get originalSubtotalValue => items.fold(0.0, (sum, item) {
    if (item.isPaidUpgrade) return sum + item.ticketSwitch!.newTicketPriceValue;
    return sum + (double.tryParse(item.originalUnitPrice) ?? 0);
  });

  String get formattedOriginalSubtotal {
    final s = formatAmount(originalSubtotalValue);
    return '$currency $s';
  }

  OrderTransaction? get latestTransaction =>
      transactions.isNotEmpty ? transactions.last : null;

  /// Unique redemption codes across all items, as (code, percentage) pairs
  /// for the Redeemed card.
  List<({String code, String percentage})> get redemptionCodes {
    final seen = <String>{};
    final result = <({String code, String percentage})>[];
    for (final item in items) {
      for (final d in item.discounts) {
        if (d.isRedemptionCode && d.code != null) {
          if (seen.add(d.code!)) {
            result.add((code: d.code!, percentage: d.percentage));
          }
        }
      }
    }
    return result;
  }

  /// [placedAt] as date and time in [locale].
  String formattedPlacedAt(String locale) {
    try {
      final dt = DateTime.parse(placedAt).toLocal();
      return formatLocalizedDateTime(dt, locale);
    } catch (_) {
      return placedAt;
    }
  }

  factory OrderDetailModel.fromJson(Map<String, dynamic> json) {
    return OrderDetailModel(
      id: json['id'] as String,
      orderNumber: json['orderNumber'] as String? ?? '',
      eventId: json['eventId'] as String? ?? '',
      customerUserId: json['customerUserId'] as String? ?? '',
      status: json['status'] as String? ?? '',
      subtotal: _p(json['subtotal']),
      discountTotal: _p(json['discountTotal']),
      activeTicketDiscountTotal: _p(json['activeTicketDiscountTotal']),
      redemptionCodeDiscountTotal: _p(json['redemptionCodeDiscountTotal']),
      accumulativeDiscountTotal: _p(json['accumulativeDiscountTotal']),
      serviceFee: _p(json['serviceFee']),
      processingFee: _p(json['processingFee']),
      total: _p(json['total']),
      currency: json['currency'] as String? ?? 'EGP',
      placedAt: json['placedAt'] as String? ?? '',
      paidAt: json['paidAt'] as String?,
      fulfilledAt: json['fulfilledAt'] as String?,
      cancelledAt: json['cancelledAt'] as String?,
      reservationExpiresAt: json['reservationExpiresAt'] as String?,
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => OrderDetailItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      transactions: (json['transactions'] as List<dynamic>? ?? [])
          .map((e) => OrderTransaction.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
