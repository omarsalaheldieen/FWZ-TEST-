/// Who a cached response belongs to: every visitor ([public]) or the
/// signed-in user or guest ([account], cleared on sign-out).
enum CacheScope { public, account }

/// How long a saved response is used without asking the server, and how
/// long it is kept at all.
class CachePolicy {
  const CachePolicy({
    required this.freshFor,
    required this.keepFor,
    required this.scope,
  });

  /// While the saved copy is younger than this, no request is sent.
  /// Zero: always refresh, the saved copy only renders instantly.
  final Duration freshFor;

  /// A saved copy older than this is deleted instead of shown.
  final Duration keepFor;

  final CacheScope scope;
}

/// One policy per cached endpoint. Tune values here only.
abstract final class CachePolicies {
  // Public, rarely changing: served without a request inside the window.
  static const events = CachePolicy(
    freshFor: Duration(minutes: 10),
    keepFor: Duration(days: 7),
    scope: CacheScope.public,
  );
  static const eventDetail = CachePolicy(
    freshFor: Duration(minutes: 10),
    keepFor: Duration(days: 7),
    scope: CacheScope.public,
  );
  static const banners = CachePolicy(
    freshFor: Duration(minutes: 10),
    keepFor: Duration(days: 7),
    scope: CacheScope.public,
  );
  static const featuredGames = CachePolicy(
    freshFor: Duration(minutes: 10),
    keepFor: Duration(days: 7),
    scope: CacheScope.public,
  );

  /// Global and per-event settings: a flipped flag reaches every user within
  /// 5 min, or at once on pull-to-refresh or maintenance retry.
  static const settings = CachePolicy(
    freshFor: Duration(minutes: 5),
    keepFor: Duration(days: 7),
    scope: CacheScope.public,
  );

  /// Event themes: shown instantly from disk; an edit reaches users within
  /// 10 min.
  static const eventTheme = CachePolicy(
    freshFor: Duration(minutes: 10),
    keepFor: Duration(days: 30),
    scope: CacheScope.public,
  );

  /// Short window: the cards show `queueCount`.
  static const activations = CachePolicy(
    freshFor: Duration(minutes: 2),
    keepFor: Duration(days: 1),
    scope: CacheScope.public,
  );

  // Instant from the saved copy, always refreshed.
  static const ticketCatalog = CachePolicy(
    freshFor: Duration.zero,
    keepFor: Duration(days: 1),
    scope: CacheScope.public,
  );

  /// Prizes page snapshot, shown only when every part was saved today.
  /// Any redemption change drops it.
  static const prizes = CachePolicy(
    freshFor: Duration.zero,
    keepFor: Duration(days: 1),
    scope: CacheScope.account,
  );
  static const quests = CachePolicy(
    freshFor: Duration.zero,
    keepFor: Duration(days: 1),
    scope: CacheScope.account,
  );
  static const myTickets = CachePolicy(
    freshFor: Duration.zero,
    keepFor: Duration(days: 7),
    scope: CacheScope.account,
  );
  static const myOrders = CachePolicy(
    freshFor: Duration.zero,
    keepFor: Duration(days: 7),
    scope: CacheScope.account,
  );
  static const notifications = CachePolicy(
    freshFor: Duration.zero,
    keepFor: Duration(days: 1),
    scope: CacheScope.account,
  );

  /// Entry state (`myState`) is per user and changes with draws; apply and
  /// scan invalidate it.
  static const raffles = CachePolicy(
    freshFor: Duration.zero,
    keepFor: Duration(days: 1),
    scope: CacheScope.account,
  );

  /// My Queues history (per user). Socket updates, join and leave drop the
  /// saved copy; the live queue state never reads the cache.
  static const myQueues = CachePolicy(
    freshFor: Duration.zero,
    keepFor: Duration(days: 1),
    scope: CacheScope.account,
  );

  /// Own score on the event page. Socket `score.updated` drops the saved
  /// copy; reconnect re-reads are live.
  static const myScore = CachePolicy(
    freshFor: Duration.zero,
    keepFor: Duration(days: 1),
    scope: CacheScope.account,
  );

  /// Board and own rank. Socket `leaderboard.updated` drops the saved copy;
  /// reconnect re-reads are live.
  static const leaderboard = CachePolicy(
    freshFor: Duration.zero,
    keepFor: Duration(days: 1),
    scope: CacheScope.account,
  );
}
