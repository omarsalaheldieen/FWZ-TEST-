/// POST /scores/scan and /scores/adjust result (adjust returns the new score).
class ScoreAdjustResultModel {
  final String userId;
  final String eventDayId;
  final String name;

  /// Display only (the ticket type chip).
  final String? ticketTypeId;
  final String? ticketType;

  final int currentScore;

  const ScoreAdjustResultModel({
    required this.userId,
    required this.eventDayId,
    required this.name,
    this.ticketTypeId,
    this.ticketType,
    required this.currentScore,
  });

  factory ScoreAdjustResultModel.fromJson(Map<String, dynamic> json) {
    return ScoreAdjustResultModel(
      userId: json['userId'] as String? ?? '',
      eventDayId: json['eventDayId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      ticketTypeId: json['ticketTypeId'] as String?,
      ticketType: json['ticketType'] as String?,
      currentScore: (json['currentScore'] as num?)?.toInt() ?? 0,
    );
  }
}

/// The two operations POST /scores/adjust accepts — see
/// [ScoreAdjustOperationApi.apiValue] for the exact wire string.
enum ScoreAdjustOperation { add, deduct }

extension ScoreAdjustOperationApi on ScoreAdjustOperation {
  String get apiValue => this == ScoreAdjustOperation.add ? 'ADD' : 'DEDUCT';
}
