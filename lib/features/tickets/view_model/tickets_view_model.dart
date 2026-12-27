import 'package:dio/dio.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/app/providers/cart_provider.dart';
import 'package:fwz/core/app/providers/event_provider.dart';
import 'package:fwz/core/app/providers/tickets_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/analytics/meta_events_service.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/core/utils/app_l10n.dart';
import 'package:fwz/core/utils/hex_color.dart';
import 'package:fwz/core/utils/ticket_date_format.dart';
import 'package:fwz/data/models/cart/cart_api_model.dart';
import 'package:fwz/data/models/event/event_model.dart';
import 'package:fwz/data/models/ticket/ticket_api_model.dart';
import 'package:fwz/data/models/ticket/ticket_switch_model.dart';
import 'package:fwz/data/models/ticket/user_ticket_model.dart';
import 'package:fwz/data/repositories/user_ticket_repository.dart';
import 'package:fwz/features/my_tickets/model/switch_candidate_model.dart';
import 'package:fwz/features/tickets/model/ticket_filter_models.dart';
import 'package:fwz/features/tickets/model/ticket_model.dart';
import 'package:fwz/features/tickets/model/tickets_feature_flags.dart';
import 'package:material_ui/material_ui.dart';

/// Grouping of the tickets list.
enum TicketViewMode { byType, byDay }

/// How a browse card relates to the user's held tickets: [owned],
/// [upgrade] (cheaper same-day ticket held), [included] or [none].
enum TicketOwnershipState { none, owned, upgrade, included }

/// Source (owned) ticket data for SwitchTicketSheet when upgrading from a
/// browse card (the price comes from the browse list).
class TicketUpgradeSource {
  final String userTicketId;
  final String ticketId;
  final String eventId;
  final String eventDayId;
  final String title;
  final String tierName;
  final String tierColorHex;
  final String dateLabel;
  final double price;

  const TicketUpgradeSource({
    required this.userTicketId,
    required this.ticketId,
    required this.eventId,
    required this.eventDayId,
    required this.title,
    required this.tierName,
    required this.tierColorHex,
    required this.dateLabel,
    required this.price,
  });
}

/// What a pre-quoted SwitchTicketSheet launch needs: the source, the target
/// candidate and the quote.
class TicketUpgradePrepared {
  final TicketUpgradeSource source;
  final SwitchCandidateModel target;
  final TicketSwitchQuoteResponse quote;

  const TicketUpgradePrepared({
    required this.source,
    required this.target,
    required this.quote,
  });
}

/// Tickets browse page: model building, search and filters, cart actions
/// with the same-day swap, and ownership with the upgrade quote.
class TicketsViewModel extends ChangeNotifier {
  final EventProvider _ep;
  final TicketsProvider _tp;
  final CartProvider _cp;
  final AppStateProvider _appState;

  TicketsViewModel({
    required EventProvider eventProvider,
    required TicketsProvider ticketsProvider,
    required CartProvider cartProvider,
    required AppStateProvider appStateProvider,
  }) : _ep = eventProvider,
       _tp = ticketsProvider,
       _cp = cartProvider,
       _appState = appStateProvider {
    // Owned tickets come from the shared UserTicketsProvider (one
    // GET /user-tickets/me per session); listen for its changes
    if (TicketsFeatureFlags.ownershipStatesEnabled) {
      UserTicketsProvider.instance.addListener(_onOwnedTicketsChanged);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tp.load();
      if (TicketsFeatureFlags.ownershipStatesEnabled) {
        // Idempotent: a no-op if already loaded or loading
        UserTicketsProvider.instance.load();
      }
      AnalyticsService.logTicketPageViewed();
      MetaEventsService.logTicketsPageViewed();
    });
  }

  void _onOwnedTicketsChanged() => notifyListeners();

  /// Cart writes, swaps and upgrade quotes finish after awaits; leaving the
  /// page meanwhile disposed this VM, and notifying then throws.
  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    if (TicketsFeatureFlags.ownershipStatesEnabled) {
      UserTicketsProvider.instance.removeListener(_onOwnedTicketsChanged);
    }
    super.dispose();
  }

  // Also waits for the first ownership check, so cards never flash "Add"
  // before turning Owned / Upgrade / Included. Later refreshes don't gate.
  bool get isLoading =>
      _tp.isLoading ||
      (!_tp.hasData && !_tp.hasError) ||
      (TicketsFeatureFlags.ownershipStatesEnabled &&
          !UserTicketsProvider.instance.hasData);
  bool get hasError => _tp.hasError; // Unused

  // Pull-to-refresh
  bool _isRefreshing = false;

  /// Refetches the catalog and, when signed in, the user's tickets. Cards
  /// stay on screen; a pull during a running refresh is ignored.
  Future<void> refresh() async {
    if (_isRefreshing) return;
    _isRefreshing = true;
    try {
      await Future.wait([
        _tp.refresh(),
        if (TicketsFeatureFlags.ownershipStatesEnabled &&
            _appState.isAuthenticated)
          UserTicketsProvider.instance.refresh(),
      ]);
    } finally {
      _isRefreshing = false;
    }
  }

  // Event meta
  String get eventTitle => _ep.eventTitle.isNotEmpty
      ? _ep.eventTitle
      : appL10n().ticketsDefaultEventTitle;
  String get eventDescription => _ep.eventDescription.isNotEmpty
      ? _ep.eventDescription
      : appL10n().ticketsDefaultEventDescription;
  String get eventVenue => _ep.venueName; // Unused
  bool get hasVenue => _ep.hasVenue; // Unused
  String? get venueMapLink => _ep.venueMapLink; // Unused

  // Date formatting

  static String formatEventDates(List<EventDayModel> days) {
    if (days.isEmpty) return 'TBA';
    final dates =
        days
            .map((day) => DateTime.tryParse(day.date))
            .whereType<DateTime>()
            .toList()
          ..sort((a, b) => a.compareTo(b));
    if (dates.isEmpty) return 'TBA';

    final Map<String, List<DateTime>> byMonth = {};
    for (final date in dates) {
      byMonth.putIfAbsent('${date.year}-${date.month}', () => []).add(date);
    }

    final year = dates.last.year;
    final segments = <String>[];
    for (final entry in byMonth.entries) {
      final datesInMonth = entry.value;
      final monthName = kMonthAbbreviations[datesInMonth.first.month - 1];
      final dayNumbers = datesInMonth.map((d) => d.day).toList();

      bool consecutive = dayNumbers.length > 1;
      for (int i = 1; i < dayNumbers.length; i++) {
        if (dayNumbers[i] != dayNumbers[i - 1] + 1) {
          consecutive = false;
          break;
        }
      }

      if (dayNumbers.length == 1) {
        segments.add('$monthName ${dayNumbers.first}');
      } else if (consecutive) {
        segments.add('$monthName ${dayNumbers.first}-${dayNumbers.last}');
      } else {
        segments.add('$monthName ${dayNumbers.join(',')}');
      }
    }
    return '${segments.join(', ')}, $year';
  }

  String get eventDates => formatEventDates(_ep.eventDays);

  // Sort helpers
  static int _compareTickets(BrowseTicketModel a, BrowseTicketModel b) {
    final da = DateTime.tryParse(a.eventDay?.date ?? '');
    final db = DateTime.tryParse(b.eventDay?.date ?? '');
    if (da == null && db == null) {
      return a.effectivePriceValue.compareTo(b.effectivePriceValue);
    }
    if (da == null) return 1;
    if (db == null) return -1;
    final dc = da.compareTo(db);
    if (dc != 0) return dc;
    return a.effectivePriceValue.compareTo(b.effectivePriceValue);
  }

  static double _tierMinPrice(List<BrowseTicketModel> t) {
    if (t.isEmpty) return double.infinity;
    return t.map((x) => x.effectivePriceValue).reduce((a, b) => a < b ? a : b);
  }

  static bool _isUnavailable(BrowseTicketModel t) =>
      t.isSoldOut || !t.isPurchasable;

  static int _compareTicketsWithAvailability(
    BrowseTicketModel a,
    BrowseTicketModel b,
  ) {
    final unavailA = _isUnavailable(a);
    final unavailB = _isUnavailable(b);
    if (unavailA != unavailB) return unavailA ? 1 : -1;
    return _compareTickets(a, b);
  }

  // TicketCard from a browse ticket
  TicketCard _toCard(BrowseTicketModel ticket) {
    final dayDetail = _ep.fullDayDetail(ticket.eventDay?.id);
    return TicketCard.fromBrowse(
      ticket,
      agenda: (dayDetail?.agenda ?? [])
          .where((a) => a.activity.trim().isNotEmpty)
          .map((a) => TicketAgendaItem(time: a.time, title: a.activity))
          .toList(),
      // Cards show the day venue only when the event has no main venue
      venue: _ep.hasVenue ? null : dayDetail?.venue,
    );
  }

  // Search
  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  void updateSearchQuery(String q) {
    if (_searchQuery == q) return;
    _searchQuery = q;
    notifyListeners();
  }

  // View mode (By Type / By Day)
  TicketViewMode _viewMode = TicketViewMode.byType;
  TicketViewMode get viewMode => _viewMode;
  bool get isByDay => _viewMode == TicketViewMode.byDay;

  void setViewMode(TicketViewMode mode) {
    if (_viewMode == mode) return;
    _viewMode = mode;
    _expanded.clear();
    _selectedTypeId = null; // type filter only applies to byType
    notifyListeners();
  }

  // Tier tab filter (By Type only; no UI sets it)
  String? _selectedTypeId;
  String? get selectedTypeId => _selectedTypeId;
  void selectTypeFilter(String? id) {
    if (_selectedTypeId == id) return;
    _selectedTypeId = id;
    notifyListeners();
  }

  // Committed filter state
  Set<String> _selectedDayIds = {};
  String? _selectedPriceRangeId;
  TicketDateRange? _customDateRange;

  Set<String> get selectedDayIds => Set.unmodifiable(_selectedDayIds);
  String? get selectedPriceRangeId => _selectedPriceRangeId;
  TicketDateRange? get customDateRange => _customDateRange;

  bool get isFilterActive =>
      _selectedDayIds.isNotEmpty ||
      _selectedPriceRangeId != null ||
      _searchQuery.isNotEmpty;

  void applyFilters({
    required Set<String> dayIds,
    required String? priceRangeId,
    required TicketDateRange? customRange,
  }) {
    _selectedDayIds = Set.from(dayIds);
    _selectedPriceRangeId = priceRangeId;
    _customDateRange = customRange;
    notifyListeners();
  }

  void resetFilters() {
    _selectedDayIds.clear();
    _selectedPriceRangeId = null;
    _customDateRange = null;
    _searchQuery = '';
    notifyListeners();
  }

  // Preview count for the filter sheet
  int countWithFilters({
    required Set<String> dayIds,
    required String? priceRangeId,
    required TicketDateRange? customRange,
  }) {
    final q = _searchQuery.toLowerCase().trim();
    final priceRange = priceRangeId != null
        ? kDefaultPriceRanges.firstWhere(
            (r) => r.id == priceRangeId,
            orElse: () => kDefaultPriceRanges.first,
          )
        : null;

    int count = 0;
    for (final tickets in _tp.ticketsByType.values) {
      for (final t in tickets) {
        if (q.isNotEmpty && !t.title.toLowerCase().contains(q)) continue;
        if (!_dateMatchesDayFilter(t.eventDay?.date, dayIds, customRange)) {
          continue;
        }
        if (priceRange != null && !priceRange.matches(t.effectivePriceValue)) {
          continue;
        }
        count++;
      }
    }
    return count;
  }

  // Day filter matching
  static bool _dateMatchesDayFilter(
    String? dateStr,
    Set<String> dayIds,
    TicketDateRange? customRange,
  ) {
    if (dayIds.isEmpty) return true;
    if (dateStr == null) return false;

    final dt = DateTime.tryParse(dateStr);
    if (dt == null) return false;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final ticketDay = DateTime(dt.year, dt.month, dt.day);

    for (final id in dayIds) {
      switch (id) {
        case 'today':
          if (ticketDay == today) return true;
          break;
        case 'tomorrow':
          if (ticketDay == today.add(const Duration(days: 1))) return true;
          break;
        case 'this_weekend':
          int daysUntilFriday = DateTime.friday - today.weekday;
          if (daysUntilFriday < 0) daysUntilFriday += 7;
          final friday = today.add(Duration(days: daysUntilFriday));
          final saturday = friday.add(const Duration(days: 1));
          if (ticketDay == friday || ticketDay == saturday) return true;
          break;
        case 'custom':
          if (customRange != null) {
            final from = DateTime(
              customRange.from.year,
              customRange.from.month,
              customRange.from.day,
            );
            final to = DateTime(
              customRange.to.year,
              customRange.to.month,
              customRange.to.day,
            );
            if (!ticketDay.isBefore(from) && !ticketDay.isAfter(to)) {
              return true;
            }
          }
          break;
      }
    }
    return false;
  }

  // Expand / collapse
  final Set<String> _expanded = {};
  bool isExpandedById(String id) => _expanded.contains(id);
  void toggleExpanded(String id) {
    if (_expanded.contains(id)) {
      _expanded.remove(id);
    } else {
      _expanded.add(id);
    }
    notifyListeners();
  }

  // Cart
  bool isInCart(String id) => _cp.isInCart(id); // Unused
  int get cartCount => _cp.cartCount;
  int quantityInCart(String id) => _cp.quantityInCart(id);
  bool isTicketBusy(String id) => _cp.isBusy(id); // Unused
  bool isTicketAdding(String id) => _cp.isAdding(id);
  bool isTicketRemoving(String id) => _cp.isRemoving(id);

  /// Another in-cart ticket on [card]'s day (never [card] itself), or null;
  /// drives the same-day lock.
  BrowseTicketModel? otherTicketInCartForSameDay(TicketCard card) {
    final targetDay = card.startDate;
    for (final list in _tp.ticketsByType.values) {
      for (final t in list) {
        if (t.id == card.id) continue;
        if (_cp.quantityInCart(t.id) <= 0) continue;
        if (formatEventDateShort(t.eventDay?.date) == targetDay) return t;
      }
    }
    return null;
  }

  bool hasOtherTicketAddedForSameDay(TicketCard card) =>
      otherTicketInCartForSameDay(card) != null;

  // Ownership (TicketsFeatureFlags.ownershipStatesEnabled)
  Iterable<UserTicketModel> get _heldTickets =>
      UserTicketsProvider.instance.tickets.where((t) => t.isActiveTab);

  /// Browse-list price of [ticketId]; null when it isn't listed.
  double? _browsePriceForTicketId(String ticketId) {
    for (final list in _tp.ticketsByType.values) {
      for (final t in list) {
        if (t.id == ticketId) return t.effectivePriceValue;
      }
    }
    return null;
  }

  /// The held instance of exactly [card]'s ticket, or null.
  UserTicketModel? _heldInstanceOfCard(TicketCard card) {
    for (final t in _heldTickets) {
      if (t.ticket.id == card.id) return t;
    }
    return null;
  }

  /// The user's instance id when they hold exactly [ticketId], else null
  /// (TicketDetailSheet's owned-features fetch).
  String? ownedUserTicketIdForTicketId(String ticketId) {
    for (final t in _heldTickets) {
      if (t.ticket.id == ticketId) return t.id;
    }
    return null;
  }

  /// A held ticket on [card]'s same event day (a DIFFERENT ticket), or
  /// null. Matches on the raw eventDay id — exact, locale-proof.
  UserTicketModel? _heldTicketForSameDay(TicketCard card) {
    if (card.eventDayId.isEmpty) return null;
    for (final t in _heldTickets) {
      if (t.ticket.id == card.id) continue;
      if (t.ticket.eventDay.id == card.eventDayId) return t;
    }
    return null;
  }

  static const double _kPriceEpsilon = 0.001;

  /// See [TicketOwnershipState]; [TicketOwnershipState.none] when the flag is
  /// off or holdings haven't loaded. Equal price is "included", not upgrade.
  TicketOwnershipState ownershipStateForCard(TicketCard card) {
    if (!TicketsFeatureFlags.ownershipStatesEnabled) {
      return TicketOwnershipState.none;
    }
    if (!UserTicketsProvider.instance.hasData) return TicketOwnershipState.none;

    if (_heldInstanceOfCard(card) != null) return TicketOwnershipState.owned;

    final held = _heldTicketForSameDay(card);
    if (held == null) return TicketOwnershipState.none;

    final heldPrice = _browsePriceForTicketId(held.ticket.id);
    if (heldPrice == null) {
      // Fail closed: the held tier isn't listed, so treat the day as covered
      return TicketOwnershipState.included;
    }

    return card.priceValue > heldPrice + _kPriceEpsilon
        ? TicketOwnershipState.upgrade
        : TicketOwnershipState.included;
  }

  /// Source-ticket bundle for SwitchTicketSheet from [card]'s Upgrade
  /// button; null when the card isn't in the upgrade state.
  TicketUpgradeSource? upgradeSourceForCard(TicketCard card) {
    final held = _heldTicketForSameDay(card);
    if (held == null) return null;
    final price = _browsePriceForTicketId(held.ticket.id);
    if (price == null) return null;
    return TicketUpgradeSource(
      userTicketId: held.id,
      ticketId: held.ticket.id,
      eventId: _ep.event?.id ?? '',
      eventDayId: held.ticket.eventDay.id,
      title: held.ticket.title,
      tierName: held.ticket.ticketType.title,
      tierColorHex: held.ticket.ticketType.iconColor,
      dateLabel: held.ticket.eventDay.date,
      price: price,
    );
  }

  /// Re-fetches holdings after a successful switch.
  Future<void> refreshOwnedTickets() => UserTicketsProvider.instance.refresh();

  // Upgrade preparation (the quote runs on the button)
  final Set<String> _upgradeQuotingIds = {};

  /// True while [card]'s Upgrade button is fetching its quote — drives the
  /// button's own loading spinner (card row + detail sheet).
  bool isUpgradeQuoting(String cardId) => _upgradeQuotingIds.contains(cardId);

  String? _upgradeQuoteError;

  /// Message for the last failed quote (the launcher shows a SnackBar).
  String? get upgradeQuoteError => _upgradeQuoteError;

  /// The browse ticket with [ticketId].
  BrowseTicketModel? _browseTicketById(String ticketId) {
    for (final list in _tp.ticketsByType.values) {
      for (final t in list) {
        if (t.id == ticketId) return t;
      }
    }
    return null;
  }

  /// [card] as the switch target candidate (tier color and date for the
  /// confirm step).
  SwitchCandidateModel? _upgradeCandidateForCard(
    TicketCard card,
    double sourcePrice,
  ) {
    final t = _browseTicketById(card.id);
    if (t == null) return null;
    final price = t.effectivePriceValue;
    return SwitchCandidateModel(
      ticketId: t.id,
      title: t.title,
      tierName: t.ticketType?.title ?? '',
      tierIconColorHex: t.ticketType?.iconColor ?? kTierFallbackHex,
      dateLabel: t.eventDay?.date ?? '',
      price: price,
      currency: 'EGP',
      badge: SwitchCandidateBadge.upgrade,
      diffFromSource: price - sourcePrice,
    );
  }

  /// Quotes the switch for [card] while its button spins, so the sheet opens
  /// straight on confirm. Null on failure, with [upgradeQuoteError] set.
  Future<TicketUpgradePrepared?> prepareUpgradeForCard(
    BuildContext context,
    TicketCard card,
  ) async {
    if (_upgradeQuotingIds.contains(card.id)) return null;

    final source = upgradeSourceForCard(card);
    final target = source == null
        ? null
        : _upgradeCandidateForCard(card, source.price);
    if (source == null || target == null) return null;

    _upgradeQuotingIds.add(card.id);
    _upgradeQuoteError = null;
    notifyListeners();

    try {
      final quote = await UserTicketRepository.instance.quoteSwitch(
        userTicketId: source.userTicketId,
        targetTicketId: card.id,
      );
      return TicketUpgradePrepared(
        source: source,
        target: target,
        quote: quote,
      );
    } on DioException catch (e) {
      final inner = e.error;
      if (context.mounted) {
        _upgradeQuoteError = AppErrorMapper.mapTicketSwitch(
          inner is AppError ? inner : AppError(code: AppErrorCode.unknown),
          context,
        );
      }
      return null;
    } catch (e, st) {
      AppLogger().error('[TicketsViewModel] upgrade quote failed', e, st);
      if (context.mounted) {
        _upgradeQuoteError = AppErrorMapper.mapTicketSwitch(
          AppError(code: AppErrorCode.unknown),
          context,
        );
      }
      return null;
    } finally {
      _upgradeQuotingIds.remove(card.id);
      notifyListeners();
    }
  }

  /// Tier name of the in-cart ticket blocking [card]'s day — shown in the
  /// locked card's "Day booked · TIER in cart" row.
  String? lockingTierNameForSameDay(TicketCard card) =>
      otherTicketInCartForSameDay(card)?.ticketType?.title;

  // Same-day swap
  final Set<String> _swappingIds = {};
  bool isTicketSwapping(String id) => _swappingIds.contains(id);

  /// Days (TicketCard.startDate) mid-swap, for both phases. Tracked by day so
  /// every same-day card stays locked, not just the displaced one.
  final Set<String> _swapInProgressDays = {};
  bool isDaySwapInProgress(String day) => _swapInProgressDays.contains(day);

  /// Removes every other in-cart ticket on [card]'s day, then adds [card]
  /// (the locked card's Swap).
  Future<void> swapTicketForSameDay(
    TicketCard card, {
    required String tierName,
    required String currency,
  }) async {
    if (_swappingIds.contains(card.id)) return;
    _swappingIds.add(card.id);
    _swapInProgressDays.add(card.startDate);
    notifyListeners();
    try {
      var other = otherTicketInCartForSameDay(card);
      while (other != null) {
        final removed = await _cp.removeOneByPurchasableId(other.id);
        if (!removed) break;
        AnalyticsService.logTicketRemovedFromCart(
          ticketId: other.id,
          ticketName: other.title,
          tierId: other.ticketType?.id ?? '',
          tierName: other.ticketType?.title ?? '',
          price: other.effectivePriceValue,
          currency: currency,
          quantityAfter: _cp.quantityInCart(other.id),
        );
        other = otherTicketInCartForSameDay(card);
      }
      await addTicketUnit(
        card.id,
        card: card,
        tierName: tierName,
        currency: currency,
      );
    } finally {
      _swappingIds.remove(card.id);
      _swapInProgressDays.remove(card.startDate);
      notifyListeners();
    }
  }

  Future<void> addTicketUnit(
    String ticketId, {
    required TicketCard card,
    required String tierName,
    required String currency,
  }) async {
    final result = await _cp.addItem(
      purchasableType: CartPurchasableType.ticket,
      purchasableId: ticketId,
    );
    if (result.success) {
      AnalyticsService.logTicketAddedToCart(
        ticketId: card.id,
        ticketName: card.eventName,
        tierId: card.tierTypeId,
        tierName: tierName,
        price: card.priceValue,
        currency: currency,
        quantityAfter: _cp.quantityInCart(ticketId),
      );
      // Meta standard fb_mobile_add_to_cart. Fires only on confirmed
      // server success, same rule as the Firebase event above.
      MetaEventsService.logAddToCart(
        ticketId: card.id,
        ticketName: card.eventName,
        price: card.priceValue,
        currency: currency,
      );
    }
    notifyListeners();
  }

  Future<void> removeTicketUnit(
    String ticketId, {
    required TicketCard card,
    required String tierName,
    required String currency,
  }) async {
    final ok = await _cp.removeOneByPurchasableId(ticketId);
    if (ok) {
      AnalyticsService.logTicketRemovedFromCart(
        ticketId: card.id,
        ticketName: card.eventName,
        tierId: card.tierTypeId,
        tierName: tierName,
        price: card.priceValue,
        currency: currency,
        quantityAfter: _cp.quantityInCart(ticketId),
      );
    }
    notifyListeners();
  }

  /// Unused: the card's ticket-type modules.
  List<String> modulesForCard(TicketCard card) {
    for (final type in _tp.ticketTypes) {
      if (type.id == card.tierTypeId) return type.modules;
    }
    return const [];
  }

  void logTicketDetailOpened(TicketCard card, String tierName) {
    final currency = _cp.cart.currency.isNotEmpty ? _cp.cart.currency : 'EGP';
    AnalyticsService.logTicketDetailOpened(
      ticketId: card.id,
      ticketName: card.eventName,
      tierId: card.tierTypeId,
      tierName: tierName,
      price: card.priceValue,
      currency: currency,
    );
    // Meta standard fb_mobile_content_view — the top of the purchase
    // funnel Meta can optimize against.
    MetaEventsService.logViewContent(
      ticketId: card.id,
      ticketName: card.eventName,
      price: card.priceValue,
      currency: currency,
    );
  }

  // Build model
  TicketsModel buildModel() {
    final types = _tp.ticketTypes;
    final byType = _tp.ticketsByType;
    final typeOrder = _tp.ticketTypeOrder;

    // By Day mode
    if (_viewMode == TicketViewMode.byDay) {
      final Map<String, List<BrowseTicketModel>> dayMap = {};
      final List<String> dayOrder = [];

      for (final typeId in typeOrder) {
        for (final ticket in byType[typeId] ?? <BrowseTicketModel>[]) {
          final dayKey = ticket.eventDay?.date ?? '__undated__';
          if (!dayMap.containsKey(dayKey)) {
            dayMap[dayKey] = [];
            dayOrder.add(dayKey);
          }
          dayMap[dayKey]!.add(ticket);
        }
      }

      // Sort chronologically; undated pushed to end
      dayOrder.sort((a, b) {
        if (a == '__undated__') return 1;
        if (b == '__undated__') return -1;
        final da = DateTime.tryParse(a);
        final db = DateTime.tryParse(b);
        if (da == null) return 1;
        if (db == null) return -1;
        return da.compareTo(db);
      });

      final dayTiers = dayOrder
          .map((dayKey) {
            final rawList = dayMap[dayKey]!;
            final sorted = <BrowseTicketModel>[...rawList]
              ..sort(_compareTicketsWithAvailability);
            // name = event day title (e.g. "Tropic Thunder")
            // description = formatted date shown as subtitle below title
            final dayTitle = rawList.first.eventDay?.title ?? '';
            final dayLabel = dayKey == '__undated__'
                ? appL10n().ticketsDateTba
                : formatEventDateShort(dayKey);
            return TicketTierSection(
              id: 'day_$dayKey',
              name: dayTitle.isNotEmpty ? dayTitle : dayLabel,
              description: dayLabel,
              dayDescription: rawList.first.eventDay?.description?.trim(),
              iconColor: '#5B6EB4',
              perks: const [],
              cards: sorted.map(_toCard).toList(),
            );
          })
          .where((t) => t.cards.isNotEmpty)
          .toList();

      if (_expanded.isEmpty && dayTiers.isNotEmpty) {
        _expanded.add(dayTiers.first.id);
      }

      return TicketsModel(
        eventTitle: eventTitle,
        eventDescription: eventDescription,
        venue: _ep.hasVenue ? _ep.venueName : null,
        venueMapLink: _ep.venueMapLink,
        venueDescription: _ep.event?.defaultVenue?.description,
        venueRules: _ep.event?.defaultVenue?.rules,
        venueFacilities: _ep.event?.defaultVenue?.facilities ?? const [],
        eventRules: _ep.event?.rules,
        eventDates: eventDates,
        attendees: '5000+ Attendees',
        tiers: dayTiers,
      );
    }

    // By Type mode (default)
    final tiers = typeOrder
        .map((typeId) {
          final type = types.firstWhere(
            (t) => t.id == typeId,
            orElse: () => TicketTypeModel(
              id: typeId,
              title: typeId,
              description: '',
              iconColor: kTierFallbackHex,
              modules: [],
            ),
          );
          final sorted = <BrowseTicketModel>[...(byType[typeId] ?? [])]
            ..sort(_compareTicketsWithAvailability);
          return TicketTierSection(
            id: type.id,
            name: type.title,
            description: type.description,
            iconColor: type.iconColor,
            // "Included" pills: feature names only, no modules fallback
            perks: type.features.map((f) => f.name).toList(),
            cards: sorted.map(_toCard).toList(),
          );
        })
        .where((t) => t.cards.isNotEmpty)
        .toList();

    tiers.sort((a, b) {
      final minA = _tierMinPrice(<BrowseTicketModel>[...(byType[a.id] ?? [])]);
      final minB = _tierMinPrice(<BrowseTicketModel>[...(byType[b.id] ?? [])]);
      return minA.compareTo(minB);
    });

    if (_expanded.isEmpty && tiers.isNotEmpty) _expanded.add(tiers.first.id);

    return TicketsModel(
      eventTitle: eventTitle,
      eventDescription: eventDescription,
      venue: _ep.hasVenue ? _ep.venueName : null,
      venueMapLink: _ep.venueMapLink,
      venueDescription: _ep.event?.defaultVenue?.description,
      venueRules: _ep.event?.defaultVenue?.rules,
      venueFacilities: _ep.event?.defaultVenue?.facilities ?? const [],
      eventRules: _ep.event?.rules,
      eventDates: eventDates,
      attendees: '5000+ Attendees',
      tiers: tiers,
    );
  }

  // Filtered tiers (committed filter state only)
  List<TicketTierSection> filteredTiers(TicketsModel model) {
    final q = _searchQuery.toLowerCase().trim();
    final priceRange = _selectedPriceRangeId != null
        ? kDefaultPriceRanges.firstWhere(
            (r) => r.id == _selectedPriceRangeId,
            orElse: () => kDefaultPriceRanges.first,
          )
        : null;
    final hasSearch = q.isNotEmpty;
    final hasDayFilter = _selectedDayIds.isNotEmpty;
    final hasPriceFilter = priceRange != null;
    final hasAny = hasSearch || hasDayFilter || hasPriceFilter;

    // Type filter only applies in byType mode; byDay uses day sections as-is
    return model.tiers
        .where(
          (tier) =>
              _viewMode == TicketViewMode.byDay ||
              _selectedTypeId == null ||
              tier.id == _selectedTypeId,
        )
        .map((tier) {
          if (!hasAny) return tier;
          final cards = tier.cards.where((card) {
            if (hasSearch && !card.eventName.toLowerCase().contains(q)) {
              return false;
            }
            if (hasDayFilter) {
              final raw = _findRaw(card.id);
              if (raw == null) return false;
              if (!_dateMatchesDayFilter(
                raw.eventDay?.date,
                _selectedDayIds,
                _customDateRange,
              )) {
                return false;
              }
            }
            if (hasPriceFilter && !priceRange.matches(card.priceValue)) {
              return false;
            }
            return true;
          }).toList();
          return TicketTierSection(
            id: tier.id,
            name: tier.name,
            description: tier.description,
            dayDescription: tier.dayDescription,
            iconColor: tier.iconColor,
            perks: tier.perks,
            cards: cards,
          );
        })
        .where((tier) => tier.cards.isNotEmpty)
        .toList();
  }

  BrowseTicketModel? _findRaw(String id) {
    for (final list in _tp.ticketsByType.values) {
      for (final t in list) {
        if (t.id == id) return t;
      }
    }
    return null;
  }
}
