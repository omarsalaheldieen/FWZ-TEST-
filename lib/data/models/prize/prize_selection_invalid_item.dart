/// One per-item entry of a PRIZE_SELECTION_INVALID error (details.items).
class PrizeSelectionInvalidItem {
  static const maxPerUserExceeded = 'MAX_PER_USER_EXCEEDED';
  static const insufficientStock = 'INSUFFICIENT_STOCK';

  final String prizeId;
  final String code;
  final int? maxPerUser;
  final int? alreadyClaimed;

  /// Units left (INSUFFICIENT_STOCK only).
  final int? remaining;

  const PrizeSelectionInvalidItem({
    required this.prizeId,
    required this.code,
    this.maxPerUser,
    this.alreadyClaimed,
    this.remaining,
  });

  /// Units the basket may still hold; null when the code doesn't say.
  int? get allowedQuantity {
    if (code == insufficientStock) return remaining;
    final max = maxPerUser;
    final claimed = alreadyClaimed;
    if (code == maxPerUserExceeded && max != null && claimed != null) {
      return claimed >= max ? 0 : max - claimed;
    }
    return null;
  }

  factory PrizeSelectionInvalidItem.fromJson(Map<String, dynamic> json) {
    return PrizeSelectionInvalidItem(
      prizeId: json['prizeId'] as String? ?? '',
      code: json['code'] as String? ?? '',
      maxPerUser: (json['maxPerUser'] as num?)?.toInt(),
      alreadyClaimed: (json['alreadyClaimed'] as num?)?.toInt(),
      remaining: (json['remaining'] as num?)?.toInt(),
    );
  }

  static List<PrizeSelectionInvalidItem> listFromDetails(
    Map<String, dynamic>? details,
  ) {
    final raw = details?['items'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map(
          (e) => PrizeSelectionInvalidItem.fromJson(e.cast<String, dynamic>()),
        )
        .toList();
  }
}

/// Result of PrizesProvider.flushSelectionForSheet (shown inline in the
/// sheet, not as the global popup).
class PrizeSelectionFlushOutcome {
  final bool success;
  final List<PrizeSelectionInvalidItem>? invalidItems;
  final String? genericError;

  const PrizeSelectionFlushOutcome.success()
    : success = true,
      invalidItems = null,
      genericError = null;

  const PrizeSelectionFlushOutcome.invalid(this.invalidItems)
    : success = false,
      genericError = null;

  const PrizeSelectionFlushOutcome.error(this.genericError)
    : success = false,
      invalidItems = null;
}
