import 'package:fwz/data/models/banner/banner_model.dart';

/// Data for the Home content sections.
class HomeContentModel {
  /// GET /banners?scope=EVENT: the hero carousel's only pages.
  final List<BannerModel> apiBanners;

  final List<QuickAction> quickActions;
  final List<ActivationCard> activations;
  final ActiveQuest? activeQuest;
  final LeaderboardData leaderboard;
  final List<Sponsor> sponsors;

  const HomeContentModel({
    this.apiBanners = const [],
    required this.quickActions,
    required this.activations,
    this.activeQuest,
    required this.leaderboard,
    required this.sponsors,
  });

  // Empty shell used while loading
  static HomeContentModel empty() => const HomeContentModel(
    apiBanners: [],
    quickActions: [],
    activations: [],
    activeQuest: null,
    leaderboard: LeaderboardData(topThree: [], rest: [], updatedAgo: ''),
    sponsors: [],
  );
}

// Quick actions row
enum QuickActionType { map, agenda, shop }

class QuickAction {
  final QuickActionType type;
  final String label;

  const QuickAction({required this.type, required this.label});
}

// Activation discovery
class ActivationCard {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final bool hasBadge;

  const ActivationCard({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    this.hasBadge = true,
  });
}

// Active quest
class ActiveQuest {
  final String title;
  final int level;
  final int progressCurrent;
  final int progressTotal;
  final String progressLabel; // e.g. "Booths Found"
  final String description;
  final String?
  highlightWord; // Bold-highlighted word in description, e.g. "Booth B"

  const ActiveQuest({
    required this.title,
    required this.level,
    required this.progressCurrent,
    required this.progressTotal,
    required this.progressLabel,
    required this.description,
    this.highlightWord,
  });

  double get progressPercent =>
      progressTotal > 0 ? progressCurrent / progressTotal : 0;
}

// Global leaderboard
class LeaderboardData {
  final List<LeaderboardEntry> topThree;
  final List<LeaderboardEntry> rest;
  final String updatedAgo;

  const LeaderboardData({
    required this.topThree,
    required this.rest,
    required this.updatedAgo,
  });
}

class LeaderboardEntry {
  final int rank;
  final String username;
  final String xp;
  final String? avatarUrl;

  const LeaderboardEntry({
    required this.rank,
    required this.username,
    required this.xp,
    this.avatarUrl,
  });
}

// Sponsors
class Sponsor {
  final String id;
  final String name;

  /// Logo for dark backgrounds (`logos.dark`), used by the first band.
  final String? logoDarkUrl;

  /// Logo for light backgrounds (`logos.light`), used by the second band.
  final String? logoLightUrl;

  const Sponsor({
    required this.id,
    required this.name,
    this.logoDarkUrl,
    this.logoLightUrl,
  });
}
