import 'dart:async';

import 'package:fwz/core/app/providers/activations_provider.dart';
import 'package:fwz/core/app/providers/banner_provider.dart';
import 'package:fwz/core/app/providers/event_day_provider.dart';
import 'package:fwz/core/app/providers/event_provider.dart';
import 'package:fwz/core/app/providers/events_provider.dart';
import 'package:fwz/core/app/providers/featured_banners_provider.dart';
import 'package:fwz/core/app/providers/featured_games_provider.dart';
import 'package:fwz/core/app/providers/leaderboard_provider.dart';
import 'package:fwz/core/app/providers/my_queues_provider.dart';
import 'package:fwz/core/app/providers/participation_provider.dart';
import 'package:fwz/core/app/providers/prizes_provider.dart';
import 'package:fwz/core/app/providers/quests_provider.dart';
import 'package:fwz/core/app/providers/raffles_provider.dart';
import 'package:fwz/core/app/providers/score_provider.dart';
import 'package:fwz/core/app/providers/settings_provider.dart';
import 'package:fwz/core/app/providers/tickets_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';

/// Keeps the event-scoped modules on the event [EventProvider] holds.
/// Their endpoints take `eventId`; all but the score are public.
abstract final class EventScope {
  static String? _eventId;

  /// Event the modules are currently scoped to.
  static String? get eventId => _eventId;

  /// Event id a catalog request sends: the scoped event, else the one
  /// [EventProvider] holds, so catalogs never split during a switch.
  static String? get requestEventId =>
      _eventId ?? EventProvider.instance.event?.id;

  /// [eventId] when known (a model's own event), else [requestEventId]:
  /// the event whose saved copies a change drops.
  static String? eventOr(String? eventId) =>
      (eventId != null && eventId.isNotEmpty) ? eventId : requestEventId;

  /// Called by EventProvider when its event id is known or changes.
  /// [loadCatalogs] false (featured fallback) scopes settings and tickets only.
  static void sync(String? eventId, {bool loadCatalogs = true}) {
    if (eventId == null || eventId == _eventId) return;
    final switched = _eventId != null;
    // Prize taps still in the debounce belong to the old event: send them
    // for it now (the request takes the event id before this switch).
    if (switched) unawaited(PrizesProvider.instance.flushPendingSelection());
    _eventId = eventId;
    // Drop the old event's catalog/today ticket; tickets refetch only if
    // the Tickets page asked for them.
    TicketsProvider.instance.scopeToEvent(eventId);
    BannerProvider.instance.scopeToEvent(eventId);
    FeaturedGamesProvider.instance.scopeToEvent(eventId);
    if (switched) UserTicketsProvider.instance.scopeToEvent(eventId);
    // Drop the old event's board/score and move the live leaderboard room.
    LeaderboardProvider.instance.scopeToEvent(eventId);
    ScoreProvider.instance.scopeToEvent(eventId);
    unawaited(SettingsProvider.instance.scopeToEvent(eventId));
    if (loadCatalogs) {
      // Queues are per event (`/participations/me?eventId=`, signed in).
      ParticipationProvider.instance.scopeToEvent(eventId);
      MyQueuesProvider.instance.scopeToEvent(eventId);
      // Today's day is per event (attendees only; settles empty for guests).
      EventDayProvider.instance.scopeToEvent(eventId);
      _reloadCatalogs();
    }
  }

  /// Back from the background: refresh what is already loaded, through
  /// the cache (no request inside the fresh window, no shimmer).
  static void onResume() {
    unawaited(SettingsProvider.instance.fetchSettings());
    final events = EventsProvider.instance;
    if (events.hasData) unawaited(events.reload());
    final featured = FeaturedBannersProvider.instance;
    if (featured.hasData) unawaited(featured.reload());
    final event = EventProvider.instance;
    if (event.hasData) unawaited(event.reload());
    if (_eventId == null) return;
    final banners = BannerProvider.instance;
    if (banners.hasData) unawaited(banners.reload());
    final games = FeaturedGamesProvider.instance;
    if (games.hasData) unawaited(games.reload());
    final activations = ActivationsProvider.instance;
    if (activations.hasData) unawaited(activations.reload());
    final quests = QuestsProvider.instance;
    if (quests.isInUse) unawaited(quests.reload());
    final raffles = RafflesProvider.instance;
    if (raffles.isInUse) unawaited(raffles.reload());
    final myQueues = MyQueuesProvider.instance;
    if (myQueues.isInUse) unawaited(myQueues.reload());
    final tickets = TicketsProvider.instance;
    if (tickets.hasData) unawaited(tickets.reload());
  }

  /// Sign-in or sign-out inside an event: refetch only the per-user data
  /// (quests, raffles, prizes, leaderboard, score) that a screen uses.
  static void onSessionChanged() {
    if (_eventId == null) return;
    final quests = QuestsProvider.instance;
    if (quests.isInUse) unawaited(quests.reload());
    final raffles = RafflesProvider.instance;
    if (raffles.isInUse) unawaited(raffles.reload());
    final prizes = PrizesProvider.instance;
    if (prizes.isInUse) unawaited(prizes.reload());
    final leaderboard = LeaderboardProvider.instance;
    if (leaderboard.isInUse) unawaited(leaderboard.reload());
    // Signed-in only; a no-op for guests.
    unawaited(ScoreProvider.instance.load());
  }

  /// Entering an event (or switching): load everything the event page shows
  /// for this event.
  static void _reloadCatalogs() {
    // Today's ticket is per event; guests settle instantly with none, so
    // eligibility gates resolve.
    final userTickets = UserTicketsProvider.instance;
    unawaited(
      userTickets.hasData ? userTickets.reloadToday() : userTickets.load(),
    );
    unawaited(ActivationsProvider.instance.reload());
    unawaited(QuestsProvider.instance.reload());
    unawaited(RafflesProvider.instance.reload());
    // Ticket catalog: TicketsProvider.scopeToEvent (just above, in sync)
    // already loads it when the Tickets page asked for it.
    // Signed-in only; a no-op for guests.
    unawaited(ScoreProvider.instance.load());
    // The leaderboard loads when a screen shows it; refetch only if in use.
    final leaderboard = LeaderboardProvider.instance;
    if (leaderboard.isInUse) unawaited(leaderboard.reloadForEvent());
    // Prizes is a lazy tab: refetch only if it was ever opened (not
    // hasData: sign-out resets it first)
    final prizes = PrizesProvider.instance;
    if (prizes.isInUse) unawaited(prizes.reloadForEvent());
  }
}
