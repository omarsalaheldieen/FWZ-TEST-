import 'package:fwz/core/utils/amount_format.dart';
import 'package:fwz/data/models/order/order_model.dart';
import 'package:fwz/l10n/app_localizations.dart';

/// Order detail ticket row: same-purchasable items collapsed into one row
/// (qty × unit) with all price display helpers.
class OrderDetailItemModel {
  final OrderDetailItem item;
  final int qty;

  const OrderDetailItemModel({required this.item, required this.qty});

  // Display helpers
  /// Face value: newTicketPrice for a paid upgrade (the API's unit prices
  /// change meaning when a discount stacks), else originalUnitPrice.
  double get _displayOriginalValue => item.isPaidUpgrade
      ? item.ticketSwitch!.newTicketPriceValue
      : (double.tryParse(item.originalUnitPrice) ?? 0);

  /// After per-item discounts: face value minus itemDiscountAmount for a paid
  /// upgrade (the owned-ticket credit is separate), else effectiveUnitPrice.
  double get _displayEffectiveValue {
    if (item.isPaidUpgrade) {
      final discount = double.tryParse(item.itemDiscountAmount) ?? 0;
      return item.ticketSwitch!.newTicketPriceValue - discount;
    }
    return double.tryParse(item.effectiveUnitPrice) ?? 0;
  }

  String unitPriceLine(String currency) {
    final d = _displayOriginalValue;
    final p = '$currency ${formatAmount(d)}';
    return qty > 1 ? '$qty × $p' : p;
  }

  /// Effective total after discounts.
  String totalPrice(String currency) {
    final t = _displayEffectiveValue * qty;
    return '$currency ${formatAmount(t)}';
  }

  /// Original (pre-discount) total, or null when there's no price difference.
  String? originalTotalPrice(String currency) {
    if (_displayOriginalValue == _displayEffectiveValue) return null;
    final t = _displayOriginalValue * qty;
    return '$currency ${formatAmount(t)}';
  }

  /// Returns a "Saved EGP X" label, or null if no discount.
  String? savedAmount(String currency, AppLocalizations l10n) {
    final d = double.tryParse(item.itemDiscountAmount) ?? 0;
    if (d <= 0) return null;
    final t = d * qty;
    final fmt = formatAmount(t);
    return l10n.receiptSavedAmount('$currency $fmt');
  }

  // Passthrough getters
  String get ticketTitle => item.ticketTitle;
  String get ticketTypeTitle => item.ticketTypeTitle;
  String get ticketTypeIconColor => item.ticketTypeIconColor;
  String dayLabel(String locale) => item.dayLabel(locale);
  bool get hasDiscount => item.hasDiscount;
  String get itemDiscountAmount => item.itemDiscountAmount;

  /// True only for a pure redemption-code discount (not combined sources).
  bool get isRedemptionCodeDiscount =>
      item.itemDiscountSource == 'REDEMPTION_CODE';

  /// Pill label — "5% off" derived from snapshot.discounts[].
  String? discountLabel(AppLocalizations l10n) => item.discountLabel(l10n);

  /// Discount tags (accumulative and redemption code, not ticket discounts),
  /// with amounts × qty for collapsed rows.
  List<({String label, bool isRedemption})> discountDetailItems(
    String currency,
    AppLocalizations l10n,
  ) {
    return item.discounts.where((d) => !d.isTicketDiscount).map((d) {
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

  // Collapse a flat list into one row per purchasable
  static List<OrderDetailItemModel> collapseItems(List<OrderDetailItem> items) {
    final map = <String, OrderDetailItemModel>{};
    for (final item in items) {
      final key = item.purchasableId;
      map[key] = map.containsKey(key)
          ? OrderDetailItemModel(item: map[key]!.item, qty: map[key]!.qty + 1)
          : OrderDetailItemModel(item: item, qty: 1);
    }
    return map.values.toList();
  }
}
