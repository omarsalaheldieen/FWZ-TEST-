import 'package:dio/dio.dart';
import 'package:fwz/data/models/raffle/raffle_model.dart';
import 'package:fwz/data/models/raffle_draw/raffle_draw_entry_model.dart';
import 'package:fwz/data/models/raffle_draw/raffle_draw_pool_model.dart';
import 'package:fwz/data/models/raffle_draw/raffle_draw_result_model.dart';
import 'package:fwz/data/repositories/raffle_draw_repository.dart';
import 'package:fwz/data/repositories/raffle_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Outcome of a draw/resolve; an enum (like OperateActionOutcome) so new
/// error cases can be added later.
enum RaffleDrawActionOutcome { success, error }

/// Raffle-draw desk state for the staff event [eventId]: picker, pool,
/// drawn cards, scan, resolves and Winners. Actions refetch.
class RaffleDrawViewModel extends ChangeNotifier {
  final RaffleDrawRepository _repo;
  final RaffleRepository _raffleRepo;

  /// Staff event the desk acts for (StaffEventProvider).
  final String eventId;

  /// GET /raffle-draws/cards page size, for walking one raffle's pages and
  /// for the Winners List's infinite scroll.
  static const int _cardsPageSize = 20;

  RaffleDrawViewModel({
    required this.eventId,
    RaffleDrawRepository? repo,
    RaffleRepository? raffleRepo,
  }) : _repo = repo ?? RaffleDrawRepository.instance,
       _raffleRepo = raffleRepo ?? RaffleRepository.instance {
    _loadRaffles();
  }

  /// Loads finish after awaits; leaving the desk meanwhile disposed this
  /// VM, and notifying then throws.
  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  // Raffle picker
  bool _isLoadingRaffles = true;
  bool get isLoadingRaffles => _isLoadingRaffles;

  bool _hasRafflesError = false;
  bool get hasRafflesError => _hasRafflesError;

  /// Every listable raffle, closed ones included (draws usually happen
  /// after the apply window closes).
  List<RaffleModel> _raffles = const [];
  List<RaffleModel> get raffles => _raffles;

  // Raffle picker search (a local, live filter)
  String _raffleSearchQuery = '';
  String get raffleSearchQuery => _raffleSearchQuery;

  void updateRaffleSearchQuery(String query) {
    final q = query.trim();
    if (_raffleSearchQuery == q) return;
    _raffleSearchQuery = q;
    notifyListeners();
  }

  /// [raffles] filtered by [raffleSearchQuery] against the raffle title,
  /// case-insensitive. Empty query → unfiltered (the whole catalog).
  List<RaffleModel> get filteredRaffles {
    if (_raffleSearchQuery.isEmpty) return raffles;
    final q = _raffleSearchQuery.toLowerCase();
    return raffles.where((r) => r.title.toLowerCase().contains(q)).toList();
  }

  RaffleModel? _selected;
  RaffleModel? get selected => _selected;

  /// Fetched here, not through the attendee RafflesProvider: that one
  /// follows the event page's scope, not the staff event.
  Future<void> _loadRaffles() async {
    try {
      final fetched = await _raffleRepo.getRaffles(eventId: eventId);
      _raffles = fetched.where((r) => r.isListable).toList();
      _hasRafflesError = false;
    } catch (_) {
      _hasRafflesError = true;
    } finally {
      _isLoadingRaffles = false;
      notifyListeners();
    }
  }

  Future<void> retryLoadRaffles() async {
    _isLoadingRaffles = true;
    _hasRafflesError = false;
    notifyListeners();
    await _loadRaffles();
  }

  void selectRaffle(RaffleModel raffle) {
    _selected = raffle;
    _searchResults = null;
    notifyListeners();
    _loadPool();
    _loadCards();
  }

  /// Back to the picker.
  void clearSelection() {
    _selected = null;
    _pool = null;
    _cards = [];
    _searchResults = null;
    notifyListeners();
  }

  // Pool (drives the CTA's count; not listed on its own)
  RaffleDrawPoolModel? _pool;
  RaffleDrawPoolModel? get pool => _pool;

  bool _isLoadingPool = false;
  bool get isLoadingPool => _isLoadingPool;

  bool _hasPoolError = false;
  bool get hasPoolError => _hasPoolError;

  Future<void> _loadPool() async {
    final raffleId = _selected?.id;
    if (raffleId == null) return;
    _isLoadingPool = true;
    _hasPoolError = false;
    notifyListeners();
    try {
      _pool = await _repo.getPool(raffleId);
      _hasPoolError = false;
    } catch (_) {
      _hasPoolError = true;
    } finally {
      _isLoadingPool = false;
      notifyListeners();
    }
  }

  Future<void> retryLoadPool() => _loadPool();

  // Pool search: the pool endpoint with ?q=, kept apart from [_pool] so
  // clearing restores the full pool without a refetch
  List<RaffleDrawUserRef>? _searchResults;
  List<RaffleDrawUserRef>? get searchResults => _searchResults;

  bool get isSearchActive => _searchResults != null;

  bool _isSearching = false;
  bool get isSearching => _isSearching;

  Future<void> search(String query) async {
    final raffleId = _selected?.id;
    final trimmed = query.trim();
    if (raffleId == null || trimmed.isEmpty) return;
    _isSearching = true;
    notifyListeners();
    try {
      final result = await _repo.getPool(raffleId, query: trimmed);
      _searchResults = result.members;
    } catch (_) {
      _searchResults = const [];
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    if (_searchResults == null) return;
    _searchResults = null;
    notifyListeners();
  }

  // Cards (drawn status)
  List<RaffleDrawEntryModel> _cards = [];

  /// Pending (DRAWN) entries only; a resolved entry drops out of the list.
  List<RaffleDrawEntryModel> get drawnParticipants => List.unmodifiable(
    _cards.where((c) => c.status == RaffleDrawEntryStatus.drawn),
  );

  bool _isLoadingParticipants = false;
  bool get isLoadingParticipants => _isLoadingParticipants;

  bool _hasParticipantsError = false;
  bool get hasParticipantsError => _hasParticipantsError;

  /// [showLoading] is false for the quiet refetch after a draw or resolve
  /// (no shimmer); first loads and user reloads show it.
  Future<void> _loadCards({bool showLoading = true}) async {
    final raffleId = _selected?.id;
    if (raffleId == null) return;
    if (showLoading) {
      _isLoadingParticipants = true;
      _hasParticipantsError = false;
      notifyListeners();
    }
    try {
      _cards = await _fetchAllCards(raffleId: raffleId);
      _hasParticipantsError = false;
    } catch (_) {
      _hasParticipantsError = true;
    } finally {
      if (showLoading) _isLoadingParticipants = false;
      notifyListeners();
    }
  }

  /// Walks every page of GET /raffle-draws/cards for [raffleId], so no card
  /// past the default page size is dropped (this list has no load more).
  Future<List<RaffleDrawEntryModel>> _fetchAllCards({
    required String raffleId,
  }) async {
    final all = <RaffleDrawEntryModel>[];
    var page = 1;
    while (true) {
      final result = await _repo.getCards(
        eventId: eventId,
        raffleId: raffleId,
        page: page,
        limit: _cardsPageSize,
      );
      all.addAll(result.items);
      if (!result.meta.hasNextPage) break;
      page = result.meta.page + 1;
    }
    return all;
  }

  Future<void> retryLoadParticipants() => _loadCards();

  /// Pull-to-refresh — reloads pool + cards, since a draw made from
  /// another device changes both.
  Future<void> refresh() async {
    await Future.wait([_loadPool(), _loadCards()]);
  }

  // Drawing
  bool _isDrawing = false;
  bool get isDrawing => _isDrawing;

  Object? _lastDrawError;
  Object? get lastDrawError => _lastDrawError;

  /// Unused: set after each draw but never read.
  RaffleDrawResultModel? lastDrawResult;

  /// Draws [count] random winners (always 1 in the app; no prize id).
  Future<RaffleDrawActionOutcome> drawRandom({int count = 1}) async {
    final raffleId = _selected?.id;
    if (raffleId == null || _isDrawing) return RaffleDrawActionOutcome.error;
    _isDrawing = true;
    _lastDrawError = null;
    notifyListeners();
    try {
      final result = await _repo.drawRandom(
        eventId: eventId,
        raffleId: raffleId,
        count: count,
      );
      await _afterDraw(result);
      lastDrawResult = result;
      return RaffleDrawActionOutcome.success;
    } catch (e) {
      _lastDrawError = e;
      return RaffleDrawActionOutcome.error;
    } finally {
      _isDrawing = false;
      notifyListeners();
    }
  }

  /// Draws a specific user (no prize id).
  Future<RaffleDrawActionOutcome> drawManual({required String userId}) async {
    final raffleId = _selected?.id;
    if (raffleId == null || _isDrawing) return RaffleDrawActionOutcome.error;
    _isDrawing = true;
    _lastDrawError = null;
    notifyListeners();
    try {
      final result = await _repo.drawManual(raffleId: raffleId, userId: userId);
      await _afterDraw(result);
      lastDrawResult = result;
      return RaffleDrawActionOutcome.success;
    } catch (e) {
      _lastDrawError = e;
      return RaffleDrawActionOutcome.error;
    } finally {
      _isDrawing = false;
      notifyListeners();
    }
  }

  /// Refetches the pool and (quietly) the cards, concurrently. poolSize
  /// always comes from the server: the base pool call returns no members.
  Future<void> _afterDraw(RaffleDrawResultModel result) async {
    await Future.wait([_loadPool(), _loadCards(showLoading: false)]);
  }

  // Scan verify
  /// POST /raffle-draws/scan; rethrows so the scan page shows the error.
  Future<RaffleDrawEntryModel> scanVerify(String qrCode) async {
    final raffleId = _selected?.id;
    if (raffleId == null) {
      throw StateError('No raffle selected');
    }
    return _repo.scanVerify(raffleId: raffleId, qrCode: qrCode);
  }

  // Resolve
  final Set<String> _resolvingEntryIds = {};
  bool isResolvingEntry(String entryId) => _resolvingEntryIds.contains(entryId);

  /// Raw error of the last failed resolve (mapped in the view); WON can fail
  /// with RAFFLE_PRIZE_EXHAUSTED, like a draw.
  Object? _lastResolveError;
  Object? get lastResolveError => _lastResolveError;

  /// Resolves [entryId] (RaffleDrawEntryModel.id) to the raw [status]
  /// ("WON", "LOST" or "REPORTED"), then quietly refetches the cards.
  Future<RaffleDrawActionOutcome> resolveEntry(
    String entryId, {
    required String status,
    String? note,
  }) async {
    if (_resolvingEntryIds.contains(entryId)) {
      return RaffleDrawActionOutcome.error;
    }
    _resolvingEntryIds.add(entryId);
    _lastResolveError = null;
    notifyListeners();
    try {
      await _repo.resolveEntry(entryId, status: status, note: note);
      await _loadCards(showLoading: false);
      return RaffleDrawActionOutcome.success;
    } catch (e) {
      _lastResolveError = e;
      return RaffleDrawActionOutcome.error;
    } finally {
      _resolvingEntryIds.remove(entryId);
      notifyListeners();
    }
  }

  /// The inner AppError of a DioException, else null (the view then shows a
  /// generic message).
  static Object? unwrapError(Object? error) =>
      error is DioException ? error.error : null;

  // Global Winners List: every raffle's cards (no raffleId), loaded the
  // first time the tab opens
  List<RaffleDrawEntryModel> _globalWinners = [];
  List<RaffleDrawEntryModel> get globalWinners =>
      List.unmodifiable(_globalWinners);

  bool _hasLoadedGlobalWinnersOnce = false;

  bool _isLoadingGlobalWinners = false;
  bool get isLoadingGlobalWinners => _isLoadingGlobalWinners;

  bool _hasGlobalWinnersError = false;
  bool get hasGlobalWinnersError => _hasGlobalWinnersError;

  // Pagination (load more near the bottom, like ScoreAdminUsersViewModel)
  bool _isLoadingMoreGlobalWinners = false;
  bool get isLoadingMoreGlobalWinners => _isLoadingMoreGlobalWinners;

  bool _hasNextGlobalWinnersPage = false;
  bool get hasNextGlobalWinnersPage => _hasNextGlobalWinnersPage;

  int _globalWinnersPage = 1;

  /// First open of the tab only; use [reloadGlobalWinners] to refresh.
  Future<void> loadGlobalWinnersIfNeeded() async {
    if (_hasLoadedGlobalWinnersOnce) return;
    await reloadGlobalWinners();
  }

  /// Full refresh — resets back to page 1 and replaces [_globalWinners]
  /// entirely (pull-to-refresh, retry, and the very first load).
  Future<void> reloadGlobalWinners() async {
    _hasLoadedGlobalWinnersOnce = true;
    _isLoadingGlobalWinners = true;
    _hasGlobalWinnersError = false;
    notifyListeners();
    await _fetchGlobalWinners(page: 1, replace: true);
    _isLoadingGlobalWinners = false;
    notifyListeners();
  }

  /// Appends the next page (from the view's scroll listener); no-op while
  /// loading or after the last page.
  Future<void> loadMoreGlobalWinners() async {
    if (_isLoadingGlobalWinners ||
        _isLoadingMoreGlobalWinners ||
        !_hasNextGlobalWinnersPage) {
      return;
    }
    _isLoadingMoreGlobalWinners = true;
    notifyListeners();
    await _fetchGlobalWinners(page: _globalWinnersPage + 1, replace: false);
    _isLoadingMoreGlobalWinners = false;
    notifyListeners();
  }

  Future<void> _fetchGlobalWinners({
    required int page,
    required bool replace,
  }) async {
    try {
      final result = await _repo.getCards(
        eventId: eventId,
        page: page,
        limit: _cardsPageSize,
      );
      _globalWinnersPage = result.meta.page;
      _hasNextGlobalWinnersPage = result.meta.hasNextPage;
      _globalWinners = replace
          ? result.items
          : [..._globalWinners, ...result.items];
      _hasGlobalWinnersError = false;
    } catch (_) {
      _hasGlobalWinnersError = true;
      if (replace) _globalWinners = [];
    }
  }
}
