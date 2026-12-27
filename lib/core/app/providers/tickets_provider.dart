import 'package:fwz/core/app/event_scope.dart';
import 'package:fwz/core/app/providers/event_provider.dart';
import 'package:fwz/core/cache/cache_first_load.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/core/utils/app_l10n.dart';
import 'package:fwz/data/models/ticket/ticket_api_model.dart';
import 'package:fwz/data/repositories/ticket_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Ticket catalog of the selected event (`GET /tickets?eventId=`, public).
/// Loads on demand (Tickets page) and follows [EventScope].
class TicketsProvider extends ChangeNotifier {
  TicketsProvider._();
  static final TicketsProvider instance = TicketsProvider._();

  // State
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null && !_isLoading;
  bool get hasData => _loaded;

  // Data
  final List<TicketTypeModel> _ticketTypes = [];
  List<TicketTypeModel> get ticketTypes => List.unmodifiable(_ticketTypes);

  final Map<String, List<BrowseTicketModel>> _ticketsByType = {};
  Map<String, List<BrowseTicketModel>> get ticketsByType =>
      Map.unmodifiable(_ticketsByType);

  final List<String> _ticketTypeOrder = [];
  List<String> get ticketTypeOrder => List.unmodifiable(_ticketTypeOrder);

  // Internal
  final TicketRepository _ctrl = TicketRepository.instance;
  bool _loaded = false;

  /// Event the catalog belongs to (follows [EventScope]).
  String? _eventId;

  /// A screen asked for the catalog; it then follows event switches.
  bool _requested = false;

  /// Drops responses that belong to an older request or event.
  int _generation = 0;

  /// Event + language the catalog on screen was loaded for.
  final ShownFor _shown = ShownFor();

  // Public API
  /// Called by TicketsViewModel on first mount. No-op if already loaded or
  /// loading. Before the event is known it waits for [scopeToEvent].
  Future<void> load() async {
    _requested = true;
    if (_loaded || _isLoading) return;
    return _fetch();
  }

  /// Called by TicketsViewModel on explicit error retry, and on sign-in /
  /// sign-out by EventScope.
  Future<void> reload() {
    _requested = true;
    return _fetch();
  }

  /// Pull-to-refresh: always the network, current catalog kept on screen;
  /// a failed refresh keeps it too.
  Future<void> refresh() {
    _requested = true;
    return _fetch(force: true);
  }

  /// Called by EventScope when the selected event changes: drops the old
  /// event's catalog and refetches if a screen already asked for it.
  void scopeToEvent(String eventId) {
    if (eventId == _eventId) return;
    _eventId = eventId;
    reset();
    if (_requested) _fetch();
  }

  void reset() {
    _generation++;
    _ticketTypes.clear();
    _ticketsByType.clear();
    _ticketTypeOrder.clear();
    _shown.clear();
    _isLoading = false;
    _errorMessage = null;
    _loaded = false;
    notifyListeners();
  }

  /// Called by EventProvider after a refresh so ticket views pick up the new
  /// day details. No-op until tickets are loaded.
  void refreshDayIndex() {
    if (!_loaded) return;
    notifyListeners();
  }

  // Fetch
  Future<void> _fetch({bool force = false}) async {
    final eventId =
        _eventId ?? EventScope.eventId ?? EventProvider.instance.event?.id;
    // Event not resolved yet (e.g. Tickets pushed with the event page):
    // stay in the loading state; scopeToEvent fetches once it is known.
    if (eventId == null) return;
    _eventId ??= eventId;

    final generation = ++_generation;
    bool isCurrent() => generation == _generation;
    // A catalog on screen stays while refreshing (no loading state).
    final shown = _loaded && _errorMessage == null && _shown.matches(eventId);
    if (!shown) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    // Saved catalog first (instant), then always the network
    // (CachePolicies.ticketCatalog has no fresh window).
    await loadCacheFirst<List<BrowseTicketModel>>(
      peek: () => _ctrl.peekTickets(eventId),
      peekSync: () => _ctrl.peekTicketsSync(eventId),
      fetch: (force) => _ctrl.browseTickets(eventId, force: force),
      hasData: shown,
      isCurrent: isCurrent,
      force: force,
      apply: (tickets, {required fromCache}) {
        _applyCatalog(tickets);
        _shown.mark(eventId);
        notifyListeners();
      },
      onError: (e, st, {required hadData}) {
        AppLogger().error('[TicketsProvider] load failed', e, st);
        // Refresh failure: keep showing the catalog already loaded.
        if (hadData) return;
        _isLoading = false;
        _errorMessage = appL10n().ticketsLoadError;
        notifyListeners();
      },
    );
  }

  /// Groups [tickets] by type in encounter order.
  void _applyCatalog(List<BrowseTicketModel> tickets) {
    _ticketTypes.clear();
    _ticketsByType.clear();
    _ticketTypeOrder.clear();

    // Group by type in encounter order (agenda comes from EventProvider).
    final typesSeen = <String, TicketTypeModel>{};

    for (final ticket in tickets) {
      final typeId = ticket.ticketType?.id;
      if (typeId == null) continue;

      if (!typesSeen.containsKey(typeId)) {
        typesSeen[typeId] = ticket.ticketType!;
        _ticketTypeOrder.add(typeId);
      }

      _ticketsByType.putIfAbsent(typeId, () => []).add(ticket);
    }

    _ticketTypes.addAll(_ticketTypeOrder.map((id) => typesSeen[id]!));

    _loaded = true;
    _isLoading = false;
    _errorMessage = null;
  }
}
