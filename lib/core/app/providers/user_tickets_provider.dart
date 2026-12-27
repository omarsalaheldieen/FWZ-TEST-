import 'package:fwz/core/app/event_scope.dart';
import 'package:fwz/core/app/providers/event_day_provider.dart';
import 'package:fwz/core/app/providers/event_provider.dart';
import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/cache/cache_first_load.dart';
import 'package:fwz/core/security/secure_storage_service.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:fwz/data/models/ticket/user_ticket_model.dart';
import 'package:fwz/data/repositories/user_ticket_repository.dart';
import 'package:material_ui/material_ui.dart';

/// The user's tickets for the selected event and today's ticket, which
/// drives the eligibility getters. Switching events drops both.
class UserTicketsProvider extends ChangeNotifier {
  UserTicketsProvider._();
  static final UserTicketsProvider instance = UserTicketsProvider._();

  static const _tag = '[UserTicketsProvider]';

  // State
  /// Requests in flight ([_fetch] and [reloadToday] can overlap); loading
  /// ends only when the last one finishes.
  int _inFlight = 0;
  bool get isLoading => _inFlight > 0;
  bool _loaded = false;

  /// Set by [reset]: a signed-out user owns no tickets, so eligibility
  /// settles empty without a request. Cleared when the next request starts.
  bool _signedOut = false;

  bool get hasData => _loaded || _signedOut;

  /// Bumped by [reset] (sign-out): a request started before it must not
  /// write the previous user's tickets back or flip the flags.
  int _session = 0;

  /// Bumped by [scopeToEvent]: a request for the previous event must not
  /// write its tickets into this event's list or mark it loaded.
  int _eventGeneration = 0;

  /// [_eventGeneration] of the list request in flight, so [load] neither
  /// repeats it nor waits on one for another event.
  int? _fetchingGeneration;

  /// Language the list on screen was loaded in.
  final ShownFor _shown = ShownFor();

  // Data
  final List<UserTicketModel> _tickets = [];
  List<UserTicketModel> get tickets => List.unmodifiable(_tickets);

  /// Today's ticket from GET /user-tickets/me/today (feeds the getters below).
  UserTicketModel? _todayTicket;

  /// Today's ticket of the selected event (null: none, or not loaded).
  UserTicketModel? get todayTicket => _todayTicket;

  /// Ticket the QR sheet shows: today's, else the active one nearest today.
  UserTicketModel? get featuredTicket =>
      _todayTicket ?? _nearestActiveTicket();

  /// This event's active ticket ([UserTicketModel.isActiveTab]) whose day is
  /// closest to today, in either direction; null when none are active.
  UserTicketModel? _nearestActiveTicket() {
    final eventId = _eventId;
    if (eventId == null) return null;
    final active = _tickets
        .where((t) => t.isActiveTab && belongsToEvent(t, eventId))
        .toList();
    if (active.isEmpty) return null;

    final todayString = EventDayProvider.instance.todayDateString;
    final today = todayString == null ? null : DateTime.tryParse(todayString);

    active.sort((a, b) {
      final dateA = DateTime.tryParse(a.ticket.eventDay.date);
      final dateB = DateTime.tryParse(b.ticket.eventDay.date);
      if (dateA == null && dateB == null) return 0;
      if (dateA == null) return 1;
      if (dateB == null) return -1;
      if (today == null) return dateA.compareTo(dateB);
      return dateA
          .difference(today)
          .abs()
          .compareTo(dateB.difference(today).abs());
    });
    return active.first;
  }

  final UserTicketRepository _repo = UserTicketRepository.instance;

  /// Drops a today-ticket response that belongs to an older request or
  /// event.
  int _todayGeneration = 0;

  /// The selected event; null before one is opened.
  static String? get _eventId =>
      EventScope.eventId ?? EventProvider.instance.event?.id;

  /// Called by EventScope on an event switch: the previous event's tickets
  /// must not show or unlock anything. [load] follows.
  void scopeToEvent(String eventId) {
    _eventGeneration++;
    _todayGeneration++;
    _fetchingGeneration = null;
    _tickets.clear();
    _shown.clear();
    _todayTicket = null;
    _loaded = false;
    notifyListeners();
  }

  // Public API
  /// Called on event entry and first mount of any consumer. No-op if this
  /// event is already loaded or loading.
  Future<void> load() async {
    if (_loaded || _fetchingGeneration == _eventGeneration) return;
    return _fetch();
  }

  /// Wraps one request: [isLoading] clears when every overlapping one ends,
  /// even if [body] throws. A request outlived by [reset] changes nothing.
  Future<void> _track(Future<void> Function(int session) body) async {
    final session = _session;
    final eventGeneration = _eventGeneration;
    _signedOut = false;
    _inFlight++;
    notifyListeners();
    try {
      await body(session);
    } catch (e, st) {
      log.error('$_tag request failed', e, st);
    } finally {
      if (session == _session) {
        _inFlight = _inFlight > 0 ? _inFlight - 1 : 0;
        // Fail-soft: _loaded means "attempted", not "succeeded". Not for
        // a request that belonged to the previous event.
        if (eventGeneration == _eventGeneration) _loaded = true;
        notifyListeners();
      }
    }
  }

  /// Signed out (no token) or storage unreadable: nothing to fetch.
  static Future<bool> _hasToken() async {
    try {
      final token = await SecureStorageService.getAccessToken();
      return token != null && token.isNotEmpty;
    } catch (e, st) {
      log.error('$_tag token read failed', e, st);
      return false;
    }
  }

  /// Explicit refresh after a purchase or check-in: the saved list shows
  /// first on an empty screen; always asks the server.
  Future<void> reload() => _fetch();

  /// Pull-to-refresh / after a gift or switch: always the network.
  Future<void> refresh() => _fetch(force: true);

  /// Refreshes only today's ticket (enough for the eligibility getters).
  /// No event open: nothing to ask, and nothing marked loaded.
  Future<void> reloadToday() async {
    if (_eventId == null) return;
    return _track((session) async {
      if (!await _hasToken()) return;
      await _loadToday(session, label: 'today ticket (lightweight refresh)');
    });
  }

  /// GET /user-tickets/me/today for the selected event. Fail-soft: on error
  /// eligibility sees "nothing used today".
  Future<void> _loadToday(int session, {required String label}) async {
    final generation = ++_todayGeneration;
    // Per event: EventScope reloads it once an event opens
    final eventId = _eventId;
    if (eventId == null) {
      if (session == _session && generation == _todayGeneration) {
        _todayTicket = null;
      }
      return;
    }
    UserTicketModel? today;
    try {
      today = await _repo.getTodayTicket(eventId: eventId);
    } catch (e, st) {
      log.error('$_tag $label failed', e, st);
    }
    // A newer request, an event switch or a sign-out owns it now.
    if (session != _session || generation != _todayGeneration) return;
    _todayTicket = today;
    final summary = today == null
        ? '(none)'
        : '${today.ticket.title} (${today.status.name})';
    log.info('$_tag $label: $summary');
  }

  /// Takes a GET /user-tickets/me fetched by My Tickets so every other
  /// consumer sees it without a second request. Other events are ignored.
  void adoptTickets(List<UserTicketModel> tickets, {String? eventId}) {
    final current = _eventId;
    if (current == null) return;
    if (eventId != null && eventId != current) return;
    _tickets
      ..clear()
      ..addAll(
        eventId == null
            ? tickets.where((t) => belongsToEvent(t, current))
            : tickets,
      );
    _shown.mark(current);
    _loaded = true;
    _signedOut = false;
    notifyListeners();
  }

  void reset() {
    _session++;
    _todayGeneration++;
    _fetchingGeneration = null;
    _tickets.clear();
    _shown.clear();
    _todayTicket = null;
    _inFlight = 0;
    _loaded = false;
    _signedOut = true;
    notifyListeners();
  }

  Future<void> _fetch({bool force = false}) async {
    // Per event: nothing to ask for before one is opened (EventScope loads
    // it on entry). Returning before [_track] keeps [hasData] false, so
    // that entry still loads the list.
    final eventId = _eventId;
    if (eventId == null) return;
    // Back on an event whose list is in memory: same frame as the switch.
    // Signed in = an account is set (account-keyed); dropped below when
    // there is no token. Today's ticket is never restored.
    if (!force &&
        !_shown.matches(eventId) &&
        ApiCache.instance.account != null) {
      final inMemory = _repo.peekMyTicketsSync(eventId: eventId);
      if (inMemory != null) {
        _tickets
          ..clear()
          ..addAll(inMemory.data);
        _shown.mark(eventId);
        notifyListeners();
      }
    }
    return _track((session) => _fetchFor(session, eventId, force: force));
  }

  Future<void> _fetchFor(
    int session,
    String eventId, {
    required bool force,
  }) async {
    final generation = _eventGeneration;
    _fetchingGeneration = generation;
    try {
      if (!await _hasToken()) {
        // No session: a list restored from memory must not stay.
        if (session == _session && generation == _eventGeneration) {
          _tickets.clear();
          _shown.clear();
        }
        return;
      }
      await _loadList(session, eventId, generation, force: force);
    } finally {
      if (_fetchingGeneration == generation) _fetchingGeneration = null;
    }

    // Separate from the list, so one failure doesn't discard the other.
    await _loadToday(session, label: 'today ticket');
  }

  /// GET /user-tickets/me?eventId= into [_tickets].
  Future<void> _loadList(
    int session,
    String eventId,
    int generation, {
    required bool force,
  }) async {
    // Saved list first (my tickets render at once; [isLoading] stays true
    // until the server answers, so eligibility still waits for it).
    await loadCacheFirst<List<UserTicketModel>>(
      peek: () => _repo.peekMyTickets(eventId: eventId),
      peekSync: () => _repo.peekMyTicketsSync(eventId: eventId),
      fetch: (force) => _repo.getMyTickets(eventId: eventId, force: force),
      hasData: _tickets.isNotEmpty && _shown.matches(eventId),
      isCurrent: () => session == _session && generation == _eventGeneration,
      force: force,
      apply: (fetched, {required fromCache}) {
        _tickets
          ..clear()
          ..addAll(fetched);
        _shown.mark(eventId);
        if (fromCache) {
          notifyListeners();
          return;
        }
        final used = _tickets.where((t) => t.status == UserTicketStatus.used);
        final usedSummary = used
            .map(
              (t) =>
                  '${t.ticket.title} (${t.ticket.ticketType.title}/'
                  '${t.ticket.ticketType.id}, day=${t.ticket.eventDay.date})',
            )
            .join(', ');
        log.info(
          '$_tag loaded ${_tickets.length} tickets for event $eventId, '
          '${used.length} USED: [$usedSummary]',
        );
      },
      // Fail-soft: eligibility sees "no used tickets" (nothing locks), or
      // the saved list.
      onError: (e, st, {required hadData}) =>
          log.error('$_tag load failed', e, st),
    );
  }

  /// Whether [ticket] is for [eventId]: its own event summary, else the
  /// selected event's day list. False when it can't be placed.
  static bool belongsToEvent(UserTicketModel ticket, String eventId) {
    final ownEventId = ticket.event?.id;
    if (ownEventId != null && ownEventId.isNotEmpty) {
      return ownEventId == eventId;
    }
    final event = EventProvider.instance.event;
    if (event == null || event.id != eventId) return false;
    return event.days.any((d) => d.id == ticket.ticket.eventDay.id);
  }

  // Eligibility helpers
  /// True once today's ticket (GET /user-tickets/me/today) is USED.
  bool get hasAnyUsedTicketToday =>
      _todayTicket != null && _todayTicket!.status == UserTicketStatus.used;

  /// Today's used ticket type id, or empty (at most one entry).
  Set<String> get usedTicketTypeIdsToday => hasAnyUsedTicketToday
      ? {_todayTicket!.ticket.ticketType.id}
      : const <String>{};

  /// Same scope as [usedTicketTypeIdsToday], formatted as "Title/id" —
  /// display-only, for the ActivationEligibility settle-summary log.
  Set<String> get usedTicketTypeLabelsToday => hasAnyUsedTicketToday
      ? {
          '${_todayTicket!.ticket.ticketType.title}/'
              '${_todayTicket!.ticket.ticketType.id}',
        }
      : const <String>{};
}
