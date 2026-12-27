import 'package:fwz/data/models/raffle_draw/raffle_draw_entry_model.dart';

/// GET /raffle-draws/pool response.
class RaffleDrawPoolModel {
  final String raffleId;
  final int poolSize;
  final List<RaffleDrawUserRef> members;

  const RaffleDrawPoolModel({
    required this.raffleId,
    required this.poolSize,
    this.members = const [],
  });

  factory RaffleDrawPoolModel.fromJson(Map<String, dynamic> json) {
    return RaffleDrawPoolModel(
      raffleId: json['raffleId'] as String? ?? '',
      // The server's own count (the member list may be truncated).
      poolSize: (json['poolSize'] as num?)?.toInt() ?? 0,
      members: (json['members'] as List<dynamic>? ?? [])
          .map((e) => RaffleDrawUserRef.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
