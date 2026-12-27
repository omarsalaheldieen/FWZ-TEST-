import 'package:dio/dio.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/data/models/ticket/user_ticket_model.dart';
import 'package:fwz/data/repositories/user_ticket_repository.dart';
import 'package:fwz/features/my_tickets/model/my_tickets_tab.dart';
import 'package:material_ui/material_ui.dart';

export 'package:fwz/features/my_tickets/model/my_tickets_tab.dart'
    show MyTicketsTab;

/// My Tickets state: the open event's owned tickets split into active and
/// history tabs, filtered by search.
class MyTicketsViewModel extends ChangeNotifier {
  // [initialTab] picks the tab shown first; [eventId] limits the list to
  // one event (null: every event).
  MyTicketsViewModel({
    MyTicketsTab initialTab = MyTicketsTab.active,
    String? eventId,
  }) : _selectedTab = initialTab,
       _eventId = eventId;

  /// Sent as `GET /user-tickets/me?eventId=`.
  final String? _eventId;

  // Loading and error state
  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  // Data
  List<UserTicketModel> _all = [];

  // Tab and search
  MyTicketsTab _selectedTab;
  MyTicketsTab get selectedTab => _selectedTab;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  void updateSearchQuery(String query) {
    final q = query.trim();
    if (_searchQuery == q) return;
    _searchQuery = q;
    _invalidateDerivedLists();
    notifyListeners();
  }

  bool _matchesSearch(UserTicketModel t) {
    if (_searchQuery.isEmpty) return true;
    final q = _searchQuery.toLowerCase();
    return t.ticket.title.toLowerCase().contains(q) ||
        t.ticket.ticketType.title.toLowerCase().contains(q);
  }

  /// Sort key from date and start time; malformed entries fall back to epoch
  /// instead of crashing the sort.
  DateTime _sortKey(UserTicketModel t) {
    final raw = '${t.ticket.eventDay.date} ${t.ticket.eventDay.startTime}';
    return DateTime.tryParse(raw) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  // Derived lists, cached until the data or search changes
  List<UserTicketModel>? _cachedActive;
  List<UserTicketModel>? _cachedHistory;

  void _invalidateDerivedLists() {
    _cachedActive = null;
    _cachedHistory = null;
  }

  // Tabs use isActiveTab/isHistoryTab: a USED ticket moves to History once
  // its day is over.
  List<UserTicketModel> get activeTickets {
    return _cachedActive ??= _buildFiltered(_all.where((t) => t.isActiveTab));
  }

  List<UserTicketModel> get historyTickets {
    return _cachedHistory ??= _buildFiltered(_all.where((t) => t.isHistoryTab));
  }

  List<UserTicketModel> _buildFiltered(Iterable<UserTicketModel> source) {
    final tickets = source.where(_matchesSearch).toList();
    tickets.sort((a, b) => _sortKey(a).compareTo(_sortKey(b)));
    return tickets;
  }

  List<UserTicketModel> get currentList =>
      _selectedTab == MyTicketsTab.active ? activeTickets : historyTickets;

  // Upgraded vs Switched badge: compares a switched ticket's tier with the
  // ticket it replaced (also in this list), via an id map built per load.
  Map<String, UserTicketModel> _byId = {};

  /// True when [t] replaced a ticket of a different tier ("Upgraded"); also
  /// true when the source isn't in the list.
  bool isTierUpgrade(UserTicketModel t) {
    final fromId = t.switchedFromUserTicketId;
    if (fromId == null) return true;
    final source = _byId[fromId];
    if (source == null) return true;
    return source.ticket.ticketType.id != t.ticket.ticketType.id;
  }

  // Tab switch
  void selectTab(MyTicketsTab tab) {
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    notifyListeners();
  }

  // Load
  /// Leaving the page mid-request disposed this VM; the late result must
  /// not notify (throws) or map its error with an unmounted context.
  bool _disposed = false;

  /// A pull-to-refresh started while the first load runs supersedes it.
  int _generation = 0;

  Future<void> load(BuildContext context) async {
    final generation = ++_generation;
    _isLoading = true;
    _error = null;
    notifyListeners();

    AppError? failure;
    try {
      final tickets = await UserTicketRepository.instance.getMyTickets(
        eventId: _eventId,
      );
      if (_disposed || generation != _generation) return;
      _all = tickets;
      // Shared with Tickets ownership, the QR sheet and eligibility: a
      // gift/transfer or switch refreshed here updates them too.
      UserTicketsProvider.instance.adoptTickets(tickets, eventId: _eventId);
      _byId = {for (final t in _all) t.id: t};
      _invalidateDerivedLists();
    } on DioException catch (e) {
      // Dio wraps AppError in DioException.error.
      final inner = e.error;
      failure = inner is AppError
          ? inner
          : AppError(code: AppErrorCode.unknown);
    } catch (_) {
      failure = AppError(code: AppErrorCode.unknown);
    }

    if (_disposed || generation != _generation) return;
    if (failure != null) {
      _error = context.mounted
          ? AppErrorMapper.map(failure, context)
          : failure.code;
    }
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  // Pull-to-refresh
  Future<void> refresh(BuildContext context) => load(context);
}
