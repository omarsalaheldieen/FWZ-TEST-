class HomeModel {
  final String displayName;
  final String username;
  final String qrCode;
  final String globalRank;
  final String points;

  const HomeModel({
    required this.displayName,
    required this.username,
    required this.qrCode,
    required this.globalRank,
    required this.points,
  });
}

// Bottom nav tab enum
enum HomeTab { home, map, qr, quests, profile }
