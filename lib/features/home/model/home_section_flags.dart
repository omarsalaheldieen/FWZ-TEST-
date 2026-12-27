/// Home section live flags: `false` renders the section blurred and
/// non-interactive (ComingSoonBlur) as a "coming soon" teaser.
class HomeSectionFlags {
  HomeSectionFlags._();

  /// Activation Discovery game cards. Blur 7 when off.
  static const bool activationsLive = true;

  /// Active Quest card. Blur 7 when off.
  static const bool activeQuestLive = true;

  /// Global Leaderboard (podium + rows). Blur 4 when off.
  static const bool leaderboardLive = true;

  /// Raffles & Giveaways cards. Blur 4 when off.
  static const bool rafflesLive = true;

  /// Map quick action, independent of [agendaLive]. Blur 4 when off.
  static const bool mapLive = false;

  /// Agenda quick action. Blur 4 when off; no agenda screen exists yet.
  static const bool agendaLive = false;

  /// Highlights: when off, hides the play-reel button (thumbnails stay sharp).
  static const bool highlightsLive = false;

  /// Tournaments (2x2 grid + registration pill). Blur 4 when off.
  static const bool tournamentsLive = true;
}
