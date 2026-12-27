/// GET /scores/leaderboard data. Ranks come from the server, never recomputed.
class LeaderboardModel {
  final String eventDayId;
  final List<LeaderboardEntryModel> items;
  final LeaderboardMeModel me;

  const LeaderboardModel({
    required this.eventDayId,
    required this.items,
    required this.me,
  });

  factory LeaderboardModel.fromJson(Map<String, dynamic> json) {
    return LeaderboardModel(
      eventDayId: json['eventDayId'] as String? ?? '',
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => LeaderboardEntryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      me: LeaderboardMeModel.fromJson(
        (json['me'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }
}

class LeaderboardEntryModel {
  final String userId;
  final String displayName;
  final String? avatar;
  final int points;
  final int rank;

  /// True only for locally-generated dummy rows (see [placeholder] below
  /// and [padLeaderboardEntries]) — never true for a real API entry.
  final bool isPlaceholder;

  const LeaderboardEntryModel({
    required this.userId,
    required this.displayName,
    required this.avatar,
    required this.points,
    required this.rank,
    this.isPlaceholder = false,
  });

  factory LeaderboardEntryModel.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntryModel(
      userId: json['userId'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      avatar: json['avatar'] as String?,
      points: (json['points'] as num?)?.toInt() ?? 0,
      rank: (json['rank'] as num?)?.toInt() ?? 0,
    );
  }

  /// A local "TBD" filler row for [rank] (display only).
  factory LeaderboardEntryModel.placeholder(int rank) => LeaderboardEntryModel(
    userId: '',
    displayName: 'TBD',
    avatar: null,
    points: 0,
    rank: rank,
    isPlaceholder: true,
  );
}

/// Pads [real] with placeholder rows, ranked after the highest real rank,
/// up to [targetCount]. Never truncates.
List<LeaderboardEntryModel> padLeaderboardEntries(
  List<LeaderboardEntryModel> real,
  int targetCount,
) {
  if (real.length >= targetCount) return real;
  final maxRank = real.isEmpty
      ? 0
      : real.map((e) => e.rank).reduce((a, b) => a > b ? a : b);
  final missing = targetCount - real.length;
  return [
    ...real,
    for (var i = 1; i <= missing; i++)
      LeaderboardEntryModel.placeholder(maxRank + i),
  ];
}

class LeaderboardMeModel {
  final int points;

  /// Null when the user has no score yet today (not the same as rank 0).
  final int? rank;

  const LeaderboardMeModel({required this.points, required this.rank});

  bool get isRanked => rank != null;

  factory LeaderboardMeModel.fromJson(Map<String, dynamic> json) {
    return LeaderboardMeModel(
      points: (json['points'] as num?)?.toInt() ?? 0,
      rank: (json['rank'] as num?)?.toInt(),
    );
  }
}
