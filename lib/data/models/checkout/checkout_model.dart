import 'package:fwz/core/utils/amount_format.dart';
import 'package:fwz/core/utils/api_price.dart';
import 'package:fwz/core/utils/hex_color.dart';

/// POST /checkout response (body { clientType: "MOBILE" }).
class CheckoutResponse {
  final String orderId;
  final String orderNumber;
  final String status;
  final String total;
  final String currency;

  /// Paymob unified checkout URL — loaded by the native SDK.
  /// Nullable: retry-payment may return null if no new session was created.
  final String? redirectUrl;

  /// Merchant reference sent to verify-payment. Retry-payment issues a new
  /// one, so always keep the latest.
  final String orderMerchantRef;

  /// Paymob order reference on their side.
  final String? providerOrderRef;

  /// Paymob payment intention reference.
  final String? providerIntentionRef;

  /// Per-payment client secret — passed to the native Paymob SDK.
  /// Unique per attempt, expires in 1 hour. Comes from backend (not app).
  final String? paymentClientSecret;

  /// Paymob public key — static, same for every payment, safe in app.
  final String? paymentPublicKey;

  final String? expiresAt;

  /// Total is 0: already fulfilled with no payment fields; skip the Paymob
  /// SDK and go straight to My Tickets.
  bool get isFreeOrder => (double.tryParse(total) ?? -1) == 0;

  const CheckoutResponse({
    required this.orderId,
    required this.orderNumber,
    required this.status,
    required this.total,
    required this.currency,
    this.redirectUrl,
    required this.orderMerchantRef,
    this.providerOrderRef,
    this.providerIntentionRef,
    this.paymentClientSecret,
    this.paymentPublicKey,
    this.expiresAt,
  });

  factory CheckoutResponse.fromJson(Map<String, dynamic> json) {
    return CheckoutResponse(
      orderId: json['orderId'] as String? ?? '',
      orderNumber: json['orderNumber'] as String? ?? '',
      status: json['status'] as String? ?? '',
      total: apiPriceString(json['total']),
      currency: json['currency'] as String? ?? 'EGP',
      redirectUrl: json['redirectUrl'] as String?,
      orderMerchantRef: json['orderMerchantRef'] as String? ?? '',
      providerOrderRef: json['providerOrderRef'] as String?,
      providerIntentionRef: json['providerIntentionRef'] as String?,
      paymentClientSecret: json['paymentClientSecret'] as String?,
      paymentPublicKey: json['paymentPublicKey'] as String?,
      expiresAt: json['expiresAt'] as String?,
    );
  }
}

// POST /orders/me/verify-payment (body { merchantRef })
class VerifyPaymentTransaction {
  final String id;
  final String status; // "SUCCEEDED" | "FAILED" | ...
  final String merchantRef; // FWZ-TXN-...
  final String providerTransactionRef; // provider-side UUID
  final String amount;
  final String currency;
  final String paymentMethodDisplay; // "Visa", "Wallet", ...
  final String? failureCode;
  final String? failureMessage;
  final String? completedAt;

  const VerifyPaymentTransaction({
    required this.id,
    required this.status,
    required this.merchantRef,
    required this.providerTransactionRef,
    required this.amount,
    required this.currency,
    required this.paymentMethodDisplay,
    this.failureCode,
    this.failureMessage,
    this.completedAt,
  });

  factory VerifyPaymentTransaction.fromJson(Map<String, dynamic> json) {
    return VerifyPaymentTransaction(
      id: json['id'] as String,
      status: json['status'] as String? ?? '',
      merchantRef: json['merchantRef'] as String? ?? '',
      providerTransactionRef: json['providerTransactionRef'] as String? ?? '',
      amount: apiPriceString(json['amount']),
      currency: json['currency'] as String? ?? 'EGP',
      paymentMethodDisplay: json['paymentMethodDisplay'] as String? ?? '',
      failureCode: json['failureCode'] as String?,
      failureMessage: json['failureMessage'] as String?,
      completedAt: json['completedAt'] as String?,
    );
  }
}

/// One snapshot.discounts[] entry: ACCUMULATIVE_DISCOUNT, REDEMPTION_CODE
/// or TICKET_DISCOUNT.
class SnapshotDiscount {
  final String source;
  final String amount;
  final String percentage;

  /// REDEMPTION_CODE only
  final String? code;

  /// ACCUMULATIVE_DISCOUNT only — e.g. "3/5 tickets"
  final String? tierLabel;

  /// TICKET_DISCOUNT only — the discount's banner text.
  final String? bannerText;

  const SnapshotDiscount({
    required this.source,
    required this.amount,
    required this.percentage,
    this.code,
    this.tierLabel,
    this.bannerText,
  });

  bool get isAccumulative => source == 'ACCUMULATIVE_DISCOUNT';
  bool get isRedemptionCode => source == 'REDEMPTION_CODE';
  bool get isTicketDiscount => source == 'TICKET_DISCOUNT';

  /// Tag label with the amount; callers filter out TICKET_DISCOUNT entries.
  ///   "Accumulative 10% −EGP 40"  /  "YE87YU2 · 20% −EGP 70"
  String detailLabel(String currency) {
    final amt = double.tryParse(amount) ?? 0;
    final amtStr = formatAmount(amt);
    if (isAccumulative) return 'Accumulative $percentage% −$currency $amtStr';
    if (isRedemptionCode && code != null) {
      return '$code · $percentage% −$currency $amtStr';
    }
    return '$percentage% −$currency $amtStr';
  }

  factory SnapshotDiscount.fromJson(Map<String, dynamic> json) {
    return SnapshotDiscount(
      source: json['source'] as String? ?? '',
      amount: apiPriceString(json['amount']),
      percentage: apiPriceString(json['percentage']),
      code: json['code'] as String?,
      tierLabel: json['tierLabel'] as String?,
      bannerText: json['bannerText'] as String?,
    );
  }
}

/// Owned-ticket upgrade echoed on the payment receipt (snapshot.switch).
/// Same shape as OrderItemTicketSwitch.
class VerifyTicketSwitchModel {
  final String switchType;
  final String currency;
  final String sourceTicketId;
  final String sourceUserTicketId;
  final String targetTicketId;
  final String oldTicketPrice;
  final String newTicketPrice;
  final String priceDifference;

  const VerifyTicketSwitchModel({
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

  factory VerifyTicketSwitchModel.fromJson(Map<String, dynamic> json) =>
      VerifyTicketSwitchModel(
        switchType: json['switchType'] as String? ?? '',
        currency: json['currency'] as String? ?? 'EGP',
        sourceTicketId: json['sourceTicketId'] as String? ?? '',
        sourceUserTicketId: json['sourceUserTicketId'] as String? ?? '',
        targetTicketId: json['targetTicketId'] as String? ?? '',
        oldTicketPrice: apiPriceString(json['oldTicketPrice']),
        newTicketPrice: apiPriceString(json['newTicketPrice']),
        priceDifference: apiPriceString(json['priceDifference']),
      );
}

class VerifyPaymentItem {
  final String id;
  final String purchasableType;
  final String purchasableId;
  final String originalUnitPrice;
  final String effectiveUnitPrice;
  final String itemDiscountAmount;

  /// ACCUMULATIVE_DISCOUNT | REDEMPTION_CODE | TICKET_DISCOUNT |
  /// TICKET_AND_ACCUMULATIVE_DISCOUNT | NO_DISCOUNT (drives the badge).
  final String itemDiscountSource;

  /// All discount entries for this item (from snapshot.discounts[]).
  final List<SnapshotDiscount> discounts;

  // Flattened from snapshot
  final String eventTitle; // e.g. "ESS - Esports Summit"
  final String ticketTitle;
  final String ticketTypeTitle;
  final String ticketTypeIconColor;
  final String? ticketCoverImage;
  final String eventDayTitle;
  final String eventDayDate;
  final String eventDayStartTime;
  // Single-discount shorthand fields
  final String? discountBannerText;
  final String? discountPercentage;

  /// Set only for an owned-ticket upgrade.
  final VerifyTicketSwitchModel? ticketSwitch;

  const VerifyPaymentItem({
    required this.id,
    required this.purchasableType,
    required this.purchasableId,
    required this.originalUnitPrice,
    required this.effectiveUnitPrice,
    required this.itemDiscountAmount,
    required this.itemDiscountSource,
    required this.discounts,
    required this.eventTitle,
    required this.ticketTitle,
    required this.ticketTypeTitle,
    required this.ticketTypeIconColor,
    this.ticketCoverImage,
    required this.eventDayTitle,
    required this.eventDayDate,
    required this.eventDayStartTime,
    this.discountBannerText,
    this.discountPercentage,
    this.ticketSwitch,
  });

  factory VerifyPaymentItem.fromJson(Map<String, dynamic> json) {
    final snap = json['snapshot'] as Map<String, dynamic>? ?? {};
    final rawDiscounts = snap['discounts'] as List<dynamic>? ?? [];
    final switchJson = snap['switch'] as Map<String, dynamic>?;
    return VerifyPaymentItem(
      id: json['id'] as String,
      purchasableType: json['purchasableType'] as String? ?? '',
      purchasableId: json['purchasableId'] as String? ?? '',
      originalUnitPrice: apiPriceString(json['originalUnitPrice']),
      effectiveUnitPrice: apiPriceString(json['effectiveUnitPrice']),
      itemDiscountAmount: apiPriceString(json['itemDiscountAmount']),
      itemDiscountSource:
          json['itemDiscountSource'] as String? ?? 'NO_DISCOUNT',
      discounts: rawDiscounts
          .map((e) => SnapshotDiscount.fromJson(e as Map<String, dynamic>))
          .toList(),
      eventTitle: snap['eventTitle'] as String? ?? '',
      ticketTitle: snap['ticketTitle'] as String? ?? '',
      ticketTypeTitle: snap['ticketTypeTitle'] as String? ?? '',
      ticketTypeIconColor:
          snap['ticketTypeIconColor'] as String? ?? kTierFallbackHex,
      ticketCoverImage: snap['ticketCoverImage'] as String?,
      eventDayTitle: snap['eventDayTitle'] as String? ?? '',
      eventDayDate: snap['eventDayDate'] as String? ?? '',
      eventDayStartTime: snap['eventDayStartTime'] as String? ?? '',
      discountBannerText: snap['discountBannerText'] as String?,
      discountPercentage: snap['discountPercentage'] as String?,
      ticketSwitch: switchJson != null
          ? VerifyTicketSwitchModel.fromJson(switchJson)
          : null,
    );
  }
}

class VerifyPaymentResponse {
  final String id; // order id
  final String orderNumber; // FWZ-20260508-0005
  final String status; // "FULFILLED" | "PAID" | "PAYMENT_FAILED" | ...
  final String subtotal;
  final String discountTotal;

  /// Ticket-level discounts only (activeTicketDiscountTotal from API).
  final String activeTicketDiscountTotal;

  /// Redemption code discounts only.
  final String redemptionCodeDiscountTotal;

  /// Accumulative (bulk/tier) discounts only.
  final String accumulativeDiscountTotal;

  final String serviceFee;
  final String processingFee;
  final String total;
  final String currency;
  final String? paidAt;
  final String? fulfilledAt;
  final List<VerifyPaymentItem> items;
  final List<VerifyPaymentTransaction> transactions;

  const VerifyPaymentResponse({
    required this.id,
    required this.orderNumber,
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
    this.paidAt,
    this.fulfilledAt,
    required this.items,
    required this.transactions,
  });

  /// True when the order is confirmed paid.
  bool get isSuccess =>
      status == 'FULFILLED' || status == 'PAID' || status == 'PAYMENT_SUCCESS';

  /// Latest transaction — the one that matters for receipt display.
  VerifyPaymentTransaction? get latestTransaction =>
      transactions.isNotEmpty ? transactions.last : null;

  /// The card was charged but the order isn't confirmed (e.g. it expired
  /// first): show "paid, not confirmed", never the plain failure screen.
  bool get isPaidButOrderNotConfirmed =>
      !isSuccess &&
      status != 'AWAITING_PAYMENT' &&
      latestTransaction?.status == 'SUCCEEDED';

  double get totalValue => double.tryParse(total) ?? 0;

  factory VerifyPaymentResponse.fromJson(Map<String, dynamic> json) {
    return VerifyPaymentResponse(
      id: json['id'] as String,
      orderNumber: json['orderNumber'] as String? ?? '',
      status: json['status'] as String? ?? '',
      subtotal: apiPriceString(json['subtotal']),
      discountTotal: apiPriceString(json['discountTotal']),
      activeTicketDiscountTotal: apiPriceString(
        json['activeTicketDiscountTotal'],
      ),
      redemptionCodeDiscountTotal: apiPriceString(
        json['redemptionCodeDiscountTotal'],
      ),
      accumulativeDiscountTotal: apiPriceString(
        json['accumulativeDiscountTotal'],
      ),
      serviceFee: apiPriceString(json['serviceFee']),
      processingFee: apiPriceString(json['processingFee']),
      total: apiPriceString(json['total']),
      currency: json['currency'] as String? ?? 'EGP',
      paidAt: json['paidAt'] as String?,
      fulfilledAt: json['fulfilledAt'] as String?,
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => VerifyPaymentItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      transactions: (json['transactions'] as List<dynamic>? ?? [])
          .map(
            (e) => VerifyPaymentTransaction.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}
