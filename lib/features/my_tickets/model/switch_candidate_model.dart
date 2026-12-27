import 'package:fwz/core/utils/amount_format.dart';

enum SwitchCandidateBadge { samePrice, upgrade, ineligible }

/// One row of the switch sheet's options list. The badge is a client-side
/// estimate; the real difference comes from the switch quote.
class SwitchCandidateModel {
  final String ticketId;
  final String title;
  final String tierName;
  final String tierIconColorHex;
  final String dateLabel;
  final double price;
  final String currency;
  final SwitchCandidateBadge badge;

  /// price - sourcePrice. Only meaningful for [SwitchCandidateBadge.upgrade]
  /// (0 for samePrice, negative for ineligible — never displayed there).
  final double diffFromSource;

  const SwitchCandidateModel({
    required this.ticketId,
    required this.title,
    required this.tierName,
    required this.tierIconColorHex,
    required this.dateLabel,
    required this.price,
    required this.currency,
    required this.badge,
    required this.diffFromSource,
  });

  bool get isSelectable => badge != SwitchCandidateBadge.ineligible;

  String get priceDisplay => formatAmount(price);

  String get diffDisplay => formatAmount(diffFromSource);
}
