import 'package:fwz/data/models/raffle_draw/raffle_draw_entry_model.dart';

/// How a draw's entries were selected (MANUAL isn't confirmed live yet).
enum RaffleDrawMethod {
  random,
  manual,
  unknown;

  static RaffleDrawMethod fromString(String? raw) {
    switch ((raw ?? '').toUpperCase()) {
      case 'RANDOM':
        return RaffleDrawMethod.random;
      case 'MANUAL':
        return RaffleDrawMethod.manual;
      default:
        return RaffleDrawMethod.unknown;
    }
  }
}

/// Result of a random (POST /raffle-draws) or manual draw.
class RaffleDrawResultModel {
  final String id;
  final String raffleId;
  final String prizeId;
  final RaffleDrawMethod method;
  final int requestedCount;
  final int drawnCount;
  final List<RaffleDrawEntryModel> entries;
  final DateTime? createdAt;

  const RaffleDrawResultModel({
    required this.id,
    required this.raffleId,
    required this.prizeId,
    required this.method,
    required this.requestedCount,
    required this.drawnCount,
    this.entries = const [],
    this.createdAt,
  });

  /// Fewer entries than requested (the pool or stock ran out); show it.
  bool get isPartial => drawnCount < requestedCount;

  factory RaffleDrawResultModel.fromJson(Map<String, dynamic> json) {
    return RaffleDrawResultModel(
      id: json['id'] as String? ?? '',
      raffleId: json['raffleId'] as String? ?? '',
      prizeId: json['prizeId'] as String? ?? '',
      method: RaffleDrawMethod.fromString(json['method'] as String?),
      requestedCount: (json['requestedCount'] as num?)?.toInt() ?? 0,
      drawnCount: (json['drawnCount'] as num?)?.toInt() ?? 0,
      entries: (json['entries'] as List<dynamic>? ?? [])
          .map((e) => RaffleDrawEntryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }
}
