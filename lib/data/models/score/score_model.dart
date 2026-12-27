/// The user's points + rank (GET /scores/me and the score.updated event).
class ScoreModel {
  final int points;
  final int rank;

  const ScoreModel({required this.points, required this.rank});

  factory ScoreModel.fromJson(Map<String, dynamic> json) {
    return ScoreModel(
      points: (json['points'] as num?)?.toInt() ?? 0,
      rank: (json['rank'] as num?)?.toInt() ?? 0,
    );
  }
}
