import 'package:fwz/core/utils/amount_format.dart';
import 'package:fwz/core/utils/ticket_date_format.dart';
import 'package:fwz/data/models/checkout/checkout_model.dart';
import 'package:fwz/l10n/app_localizations.dart';

/// One receipt line (one per ticket in the order).
class PaymentReceiptItem {
  final String purchasableId;
  final String ticketTitle;
  final String ticketTypeTitle;
  final String ticketTypeIconColor;
  final String eventDayTitle;
  final String eventDayDate;
  final String eventDayStartTime;
  final String unitPrice; // effectiveUnitPrice
  final String originalUnitPrice; // before discount (may equal unitPrice)
  final String itemDiscountAmount;
  final String itemDiscountSource; // e.g. REDEMPTION_CODE, TICKET_DISCOUNT
  final String currency;
  final List<SnapshotDiscount> discounts; // parsed from snapshot.discounts[]

  /// Owned-ticket upgrade data; null for regular items.
  final VerifyTicketSwitchModel? ticketSwitch;

  const PaymentReceiptItem({
    required this.purchasableId,
    required this.ticketTitle,
    required this.ticketTypeTitle,
    required this.ticketTypeIconColor,
    required this.eventDayTitle,
    required this.eventDayDate,
    required this.eventDayStartTime,
    required this.unitPrice,
    required this.originalUnitPrice,
    required this.itemDiscountAmount,
    required this.itemDiscountSource,
    required this.currency,
    this.discounts = const [],
    this.ticketSwitch,
  });

  // Getters
  String get formattedUnitPrice {
    final d = double.tryParse(unitPrice);
    if (d == null) return '$currency $unitPrice';
    final fmt = formatAmount(d);
    return '$currency $fmt';
  }

  String get formattedOriginalUnitPrice {
    final d = double.tryParse(originalUnitPrice);
    if (d == null) return '$currency $originalUnitPrice';
    final fmt = formatAmount(d);
    return '$currency $fmt';
  }

  /// "date · start time" in [locale]; either part alone when one is missing.
  String dayLabel(String locale) {
    final date = _formattedDate(locale);
    final time = _formattedStartTime(locale);
    if (date.isNotEmpty && time.isNotEmpty) return '$date · $time';
    if (date.isNotEmpty) return date;
    return time;
  }

  String _formattedDate(String locale) {
    try {
      final dt = DateTime.parse(eventDayDate);
      return formatLocalizedDate(dt, locale);
    } catch (_) {
      return eventDayDate;
    }
  }

  String _formattedStartTime(String locale) {
    try {
      final parts = eventDayStartTime.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      return formatLocalizedTime(DateTime(2000, 1, 1, hour, minute), locale);
    } catch (_) {
      return eventDayStartTime;
    }
  }

  /// True when this item's discount is purely a redemption code.
  bool get isRedemptionCodeDiscount => itemDiscountSource == 'REDEMPTION_CODE';

  /// % pill label from a TICKET_DISCOUNT entry; null (no pill) otherwise.
  String? discountLabel(AppLocalizations l10n) {
    final td = discounts.where((d) => d.isTicketDiscount).firstOrNull;
    if (td == null) return null;
    final pct = td.percentage;
    if (pct.isEmpty || pct == '0') return null;
    final d = double.tryParse(pct) ?? 0;
    final s = formatAmount(d, decimals: 1);
    return l10n.cartDiscountBadge(s);
  }

  /// Detail badges for non-TICKET_DISCOUNT discounts; [qty] turns per-unit
  /// amounts into row totals.
  List<({String label, bool isRedemption})> discountDetailItems(
    int qty,
    AppLocalizations l10n,
  ) {
    return discounts.where((d) => !d.isTicketDiscount).map((d) {
      final amt = (double.tryParse(d.amount) ?? 0) * qty;
      final amtStr = formatAmount(amt);
      final String label;
      if (d.isAccumulative) {
        label = l10n.receiptAccumulativeDiscountLabel(
          d.percentage,
          currency,
          amtStr,
        );
      } else if (d.isRedemptionCode && d.code != null) {
        label = l10n.receiptRedemptionDiscountLabel(
          d.code!,
          d.percentage,
          currency,
          amtStr,
        );
      } else {
        label = l10n.receiptGenericDiscountLabel(
          d.percentage,
          currency,
          amtStr,
        );
      }
      return (label: label, isRedemption: d.isRedemptionCode);
    }).toList();
  }

  factory PaymentReceiptItem.fromVerifyItem(
    VerifyPaymentItem item,
    String currency,
  ) {
    return PaymentReceiptItem(
      purchasableId: item.purchasableId,
      ticketTitle: item.ticketTitle,
      ticketTypeTitle: item.ticketTypeTitle,
      ticketTypeIconColor: item.ticketTypeIconColor,
      eventDayTitle: item.eventDayTitle,
      eventDayDate: item.eventDayDate,
      eventDayStartTime: item.eventDayStartTime,
      unitPrice: item.effectiveUnitPrice,
      originalUnitPrice: item.originalUnitPrice,
      itemDiscountAmount: item.itemDiscountAmount,
      itemDiscountSource: item.itemDiscountSource,
      currency: currency,
      discounts: item.discounts,
      ticketSwitch: item.ticketSwitch,
    );
  }
}

/// Full receipt, built from VerifyPaymentResponse.
class PaymentReceiptModel {
  final String orderNumber;
  final String transactionRef;
  final String providerTransactionRef;
  final String paymentMethod;
  final String subtotal;
  final String discountTotal;
  final String activeTicketDiscountTotal;
  final String redemptionCodeDiscountTotal;
  final String accumulativeDiscountTotal;
  final String serviceFee;
  final String processingFee;
  final String total;
  final String currency;

  /// Raw ISO payment time; empty when the backend sends none.
  final String paidAt;
  final String paymentStatus;
  final List<PaymentReceiptItem> items;

  const PaymentReceiptModel({
    required this.orderNumber,
    required this.transactionRef,
    required this.providerTransactionRef,
    required this.paymentMethod,
    required this.subtotal,
    required this.discountTotal,
    required this.activeTicketDiscountTotal,
    required this.redemptionCodeDiscountTotal,
    required this.accumulativeDiscountTotal,
    required this.serviceFee,
    required this.processingFee,
    required this.total,
    required this.currency,
    required this.paidAt,
    required this.paymentStatus,
    required this.items,
  });

  /// [paidAt] as date and time in [locale].
  String formattedPaidAt(String locale) {
    if (paidAt.isEmpty) return '';
    try {
      final dt = DateTime.parse(paidAt).toLocal();
      return formatLocalizedDateTime(dt, locale);
    } catch (_) {
      return paidAt;
    }
  }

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

  /// Sum of owned-ticket credits on paid-upgrade items (mirrors
  /// CartModel.ownedUpgradeTotalValue); other switch types aren't credits.
  double get ownedUpgradeTotalValue => items.fold<double>(
    0,
    (sum, item) =>
        sum +
        (item.ticketSwitch?.isPaidUpgrade == true
            ? item.ticketSwitch!.oldTicketPriceValue
            : 0),
  );
  bool get hasOwnedUpgrade => ownedUpgradeTotalValue > 0.001;

  // Formatters
  String get formattedTotal => _fmt(total);
  String get formattedSubtotal => _fmt(subtotal);
  String get formattedDiscount => _fmt(discountTotal);
  String get formattedTicketDiscount => _fmt(activeTicketDiscountTotal);
  String get formattedRedemptionDiscount => _fmt(redemptionCodeDiscountTotal);
  String get formattedAccumulativeDiscount => _fmt(accumulativeDiscountTotal);
  String get formattedServiceFee => _fmt(serviceFee);
  String get formattedProcessingFee => _fmt(processingFee);

  /// Owned-ticket total, formatted like the other breakdown lines.
  String get formattedOwnedUpgradeTotal =>
      _fmt(ownedUpgradeTotalValue.toString());

  String _fmt(String amount) {
    final d = double.tryParse(amount);
    if (d == null) return '$currency $amount';
    final s = formatAmount(d);
    return '$currency $s';
  }

  // Paid-upgrade items count the new ticket's full price (their
  // originalUnitPrice is only the difference), so Subtotal minus the
  // Owned Ticket credit equals Total.
  double get originalSubtotalValue => items.fold(0.0, (sum, item) {
    final ts = item.ticketSwitch;
    if (ts != null && ts.isPaidUpgrade) return sum + ts.newTicketPriceValue;
    return sum + (double.tryParse(item.originalUnitPrice) ?? 0);
  });

  String get formattedOriginalSubtotal {
    final s = formatAmount(originalSubtotalValue);
    return '$currency $s';
  }

  double get totalAmountValue => double.tryParse(total) ?? 0;

  /// Unique redemption codes across all items, for the Redeemed card.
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

  // Build from the verify-payment response
  factory PaymentReceiptModel.fromVerify(VerifyPaymentResponse res) {
    final txn = res.latestTransaction;

    return PaymentReceiptModel(
      orderNumber: res.orderNumber,
      transactionRef: txn?.merchantRef ?? res.orderNumber,
      providerTransactionRef: txn?.providerTransactionRef ?? '',
      paymentMethod: txn?.paymentMethodDisplay ?? '',
      subtotal: res.subtotal,
      discountTotal: res.discountTotal,
      activeTicketDiscountTotal: res.activeTicketDiscountTotal,
      redemptionCodeDiscountTotal: res.redemptionCodeDiscountTotal,
      accumulativeDiscountTotal: res.accumulativeDiscountTotal,
      serviceFee: res.serviceFee,
      processingFee: res.processingFee,
      total: res.total,
      currency: res.currency,
      paidAt: res.paidAt ?? '',
      paymentStatus: res.isSuccess ? 'Success' : 'Failed',
      items: res.items
          .map((i) => PaymentReceiptItem.fromVerifyItem(i, res.currency))
          .toList(),
    );
  }
}
