import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fwz/core/app/event_scope.dart';
import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/cache/cache_first_load.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/security/secure_storage_service.dart';
import 'package:fwz/core/services/app_review/app_review_service.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/core/storage/app_storage.dart';
import 'package:fwz/core/utils/app_l10n.dart';
import 'package:fwz/data/models/prize/prize_model.dart';
import 'package:fwz/data/models/prize/prize_selection_invalid_item.dart';
import 'package:fwz/data/models/prize/redemption_model.dart';
import 'package:fwz/data/repositories/prize_repository.dart';
import 'package:fwz/data/repositories/redemption_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Coalesces stepper taps into one selection PUT.
const Duration _kSelectionDebounce = Duration(milliseconds: 600);

/// Prize catalog, redemption context, draft selection and reservation.
/// Points and draft are per day: dropped at local midnight and refetched.
class PrizesProvider extends ChangeNotifier with WidgetsBindingObserver {
  PrizesProvider._();
  static final PrizesProvider instance = PrizesProvider._();

  final PrizeRepository _prizeRepo = PrizeRepository.instance;
  final RedemptionRepository _redemptionRepo = RedemptionRepository.instance;

  // Catalog state
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null && !_isLoading;
  bool get hasData => _loaded;

  final List<PrizeModel> _prizes = [];

  /// Active prizes only (inactive ones are hidden).
  List<PrizeModel> get prizes =>
      List.unmodifiable(_prizes.where((p) => p.isActive));

  bool _loaded = false;
  int _generation = 0;

  // Context state
  RedemptionContextModel _context = const RedemptionContextModel.empty();
  RedemptionContextModel get redemptionContext => _context;

  /// Spendable balance from the redemption context (not ScoreProvider).
  int get balance => _context.balance;

  bool get canRedeem => _context.canRedeem;

  // Selection state
  RedemptionSelectionModel _selection = const RedemptionSelectionModel.empty();
  RedemptionSelectionModel get selection => _selection;

  /// Optimistic prizeId → quantity map the grid renders from.
  Map<String, int> _selectionQty = {};

  /// Read-only view for widgets.
  Map<String, int> get selectionQuantities => Map.unmodifiable(_selectionQty);

  int quantityOf(String prizeId) => _selectionQty[prizeId] ?? 0;

  /// Total units in the draft basket — what the floating pill counts.
  int get selectedUnitCount =>
      _selectionQty.values.fold<int>(0, (sum, q) => sum + q);

  /// Locally-computed basket total, so the UI doesn't lag a debounce
  /// behind on the points figure. Reconciled from the server on flush.
  int get selectedPointsTotal {
    var total = 0;
    for (final entry in _selectionQty.entries) {
      final prize = prizeById(entry.key);
      if (prize != null) total += prize.requiredPoints * entry.value;
    }
    return total;
  }

  bool _isSavingSelection = false;
  bool get isSavingSelection => _isSavingSelection;

  /// True from the tap until the change is saved (debounce + request).
  bool get isSelectionPending =>
      _confirmingSnapshot || _selectionDebounce != null || _isSavingSelection;

  /// Prize ids changed since the last confirmed save (per-card busy state).
  final Set<String> _dirtyPrizeIds = {};

  bool isPrizeSelectionPending(String prizeId) =>
      _confirmingSnapshot ||
      (isSelectionPending && _dirtyPrizeIds.contains(prizeId));

  String? _selectionError;
  String? get selectionError => _selectionError;

  /// Per-item details of a PRIZE_SELECTION_INVALID save failure; null for
  /// other failures (see [selectionError]).
  List<PrizeSelectionInvalidItem>? _selectionInvalidItems;
  List<PrizeSelectionInvalidItem>? get selectionInvalidItems =>
      _selectionInvalidItems;

  /// Consumes the invalid-selection error so the sheet shows only once.
  void clearSelectionInvalidItems() {
    if (_selectionInvalidItems == null) return;
    _selectionInvalidItems = null;
    notifyListeners();
  }

  /// Last server rejection per prize, kept after the sheet closes so the
  /// grid can mark the card; dropped on the next good save or load.
  Map<String, PrizeSelectionInvalidItem> _rejectedItems = {};

  /// Why the basket's [prizeId] line can't be redeemed; null when it's fine
  /// or not in the basket. The server's rejection first, then the catalog.
  PrizeSelectionInvalidItem? invalidItemFor(String prizeId) {
    final quantity = quantityOf(prizeId);
    if (quantity == 0) return null;

    final rejected = _rejectedItems[prizeId];
    if (rejected != null) {
      final allowed = rejected.allowedQuantity;
      if (allowed == null || quantity > allowed) return rejected;
    }

    final prize = prizeById(prizeId);
    if (prize == null) return null;
    if (prize.isSoldOut || quantity > prize.remainingQuantity) {
      return PrizeSelectionInvalidItem(
        prizeId: prizeId,
        code: PrizeSelectionInvalidItem.insufficientStock,
        remaining: prize.isSoldOut || prize.isOutOfStock
            ? 0
            : prize.remainingQuantity,
      );
    }
    if (quantity > prize.remainingAllowance) {
      return PrizeSelectionInvalidItem(
        prizeId: prizeId,
        code: PrizeSelectionInvalidItem.maxPerUserExceeded,
        maxPerUser: prize.maxPerUser,
        alreadyClaimed: prize.maxPerUser - prize.remainingAllowance,
      );
    }
    return null;
  }

  /// Every invalid line of the basket.
  List<PrizeSelectionInvalidItem> get invalidItems => [
    for (final id in _selectionQty.keys) ?invalidItemFor(id),
  ];

  Timer? _selectionDebounce;

  // Reservation state
  RedemptionReservationModel? _reservation;
  RedemptionReservationModel? get reservation => _reservation;

  /// True when a PENDING, not-yet-expired reservation exists — the Prizes
  /// tab shows the "my confirmed request" screen instead of the grid.
  bool get hasActiveReservation => _reservation?.isActive ?? false;

  bool _isMutatingReservation = false;
  bool get isMutatingReservation =>
      _confirmingSnapshot || _isMutatingReservation;

  /// The saved snapshot shows while the server copy loads: steppers and
  /// request buttons stay busy and ignore taps.
  bool _confirmingSnapshot = false;

  /// Event + language the data on screen was loaded for.
  final ShownFor _shown = ShownFor();

  String? _reservationError;
  String? get reservationError => _reservationError;

  /// Per-item details of a PRIZE_SELECTION_INVALID confirm failure.
  List<PrizeSelectionInvalidItem>? _reservationInvalidItems;
  List<PrizeSelectionInvalidItem>? get reservationInvalidItems =>
      _reservationInvalidItems;

  void clearReservationInvalidItems() {
    if (_reservationInvalidItems == null) return;
    _reservationInvalidItems = null;
    notifyListeners();
  }

  // Lookup
  PrizeModel? prizeById(String id) {
    for (final p in _prizes) {
      if (p.id == id) return p;
    }
    return null;
  }

  // Public API
  /// Called by PrizesViewModel on first mount. No-op if already loaded
  /// today; data from an earlier day is dropped and refetched.
  Future<void> load() async {
    _requested = true;
    if (_isFromAnotherDay) {
      _dropStaleDay();
      return _fetchAll();
    }
    if (_loaded || _isLoading) return;
    return _fetchAll();
  }

  /// Retry, pull-to-refresh, sign-in or language switch: always the server
  /// (10 s floor applies); the shown data stays meanwhile.
  Future<void> reload() {
    _requested = true;
    return _fetchAll(force: true);
  }

  /// Event entry or switch: the event's saved snapshot (same day) shows at
  /// once, buttons busy until the server confirms; then the server.
  Future<void> reloadForEvent() {
    _requested = true;
    return _fetchAll();
  }

  /// A screen asked for prizes this session (survives [reset]), so
  /// EventScope refetches them on event switch and sign-in/out.
  bool _requested = false;
  bool get isInUse => _requested;

  /// Event every redemption request is scoped to (same rule as GET
  /// /prizes). Throws when none is selected.
  static String _requireEventId() {
    final eventId = EventScope.requestEventId;
    if (eventId == null) {
      throw StateError('No event selected for a redemption request');
    }
    return eventId;
  }

  /// Re-checks only the reservation (it can expire or be fulfilled meanwhile).
  Future<void> refreshReservation() async {
    final token = await SecureStorageService.getAccessToken();
    if (token == null || token.isEmpty) return;
    final eventId = EventScope.requestEventId;
    if (eventId == null) return;
    try {
      _reservation = await _redemptionRepo.getReservation(eventId: eventId);
      notifyListeners();
    } catch (e, st) {
      AppLogger().error('[PrizesProvider] reservation refresh failed', e, st);
      // Silent: keep the reservation screen the user is looking at.
    }
  }

  // Day rollover (the loaded day lives in AppStorage)
  /// Fires just after the next local midnight while the app runs.
  Timer? _midnightTimer;

  /// Registered on the first load, so the singleton never touches the
  /// binding before the app has started.
  bool _observingLifecycle = false;

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Only while data is held: a cold start has nothing stale to drop.
  bool get _isFromAnotherDay {
    if (!_loaded) return false;
    final day = AppStorage.getPrizesPointsDay();
    return day != null && day != _today();
  }

  /// Saves today as the loaded day and arms the midnight timer.
  void _stampToday() {
    final today = _today();
    unawaited(AppStorage.setPrizesPointsDay(today));
    _scheduleMidnightCheck(today);
    if (!_observingLifecycle) {
      WidgetsBinding.instance.addObserver(this);
      _observingLifecycle = true;
    }
  }

  /// [loadedDay] defaults to the stored day.
  void _scheduleMidnightCheck([DateTime? loadedDay]) {
    _midnightTimer?.cancel();
    final day = loadedDay ?? AppStorage.getPrizesPointsDay();
    if (day == null) return;
    // DateTime(y, m, d + 1) is local midnight, DST-safe; +1s so now() is
    // already the new day when it fires.
    final midnight = DateTime(day.year, day.month, day.day + 1);
    final wait =
        midnight.difference(DateTime.now()) + const Duration(seconds: 1);
    _midnightTimer = Timer(
      wait.isNegative ? Duration.zero : wait,
      _rollOverIfNewDay,
    );
  }

  /// Timers don't run while the app is suspended, so resume checks too.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _rollOverIfNewDay();
  }

  void _rollOverIfNewDay() {
    if (!_isFromAnotherDay) {
      // Fired early (clock change): wait for the real midnight
      _scheduleMidnightCheck();
      return;
    }
    _dropStaleDay();
    // Refetch only if a screen uses prizes; otherwise the next load() does.
    if (_requested) unawaited(_fetchAll());
  }

  void _dropStaleDay() {
    AppLogger().info(
      "[PrizesProvider] new day: dropping the previous day's balance, "
      'selection and reservation',
    );
    reset();
  }

  void reset() {
    _generation++;
    _midnightTimer?.cancel();
    _midnightTimer = null;
    unawaited(AppStorage.setPrizesPointsDay(null));
    _selectionDebounce?.cancel();
    _selectionDebounce = null;
    _prizes.clear();
    _shown.clear();
    _confirmingSnapshot = false;
    _isLoading = false;
    _errorMessage = null;
    _loaded = false;
    _context = const RedemptionContextModel.empty();
    _selection = const RedemptionSelectionModel.empty();
    _selectionQty = {};
    _dirtyPrizeIds.clear();
    _isSavingSelection = false;
    _selectionError = null;
    _selectionInvalidItems = null;
    _rejectedItems = {};
    _reservation = null;
    _isMutatingReservation = false;
    _reservationError = null;
    _reservationInvalidItems = null;
    notifyListeners();
  }

  // Selection mutation
  /// Sets the draft quantity for [prizeId] (clamped) and schedules a save.
  void setQuantity(String prizeId, int quantity) {
    if (_confirmingSnapshot) return;
    final prize = prizeById(prizeId);
    if (prize == null) return;

    // Clamp to the per-user allowance and the remaining stock.
    final ceiling = prize.maxSelectable;
    final next = quantity.clamp(0, ceiling);

    if (next == quantityOf(prizeId)) return;

    if (next == 0) {
      _selectionQty.remove(prizeId);
    } else {
      _selectionQty[prizeId] = next;
    }
    _dirtyPrizeIds.add(prizeId);
    _selectionError = null;
    _selectionInvalidItems = null;
    // Schedule before notifying so the first rebuild already shows pending.
    _scheduleSelectionFlush();
    notifyListeners();
  }

  void increment(String prizeId) =>
      setQuantity(prizeId, quantityOf(prizeId) + 1);

  /// An invalid line drops straight to what the server allows, since every
  /// step in between would be rejected.
  void decrement(String prizeId) {
    final next = quantityOf(prizeId) - 1;
    final allowed = invalidItemFor(prizeId)?.allowedQuantity;
    setQuantity(prizeId, allowed != null && allowed < next ? allowed : next);
  }

  void _scheduleSelectionFlush() {
    _selectionDebounce?.cancel();
    _selectionDebounce = Timer(_kSelectionDebounce, () {
      _selectionDebounce = null;
      _flushSelection();
    });
  }

  /// Lands any pending debounced write now (before request/confirm).
  Future<void> flushPendingSelection() async {
    if (_selectionDebounce == null) return;
    _selectionDebounce!.cancel();
    _selectionDebounce = null;
    await _flushSelection();
  }

  /// Like [flushPendingSelection], but returns the outcome instead of
  /// broadcasting it (the detail sheet shows errors inline).
  Future<PrizeSelectionFlushOutcome> flushSelectionForSheet() async {
    _selectionDebounce?.cancel();
    _selectionDebounce = null;
    return _flushSelection(broadcast: false);
  }

  Future<PrizeSelectionFlushOutcome> _flushSelection({
    bool broadcast = true,
  }) async {
    // Snapshot: the user may keep tapping while this request is in flight.
    final outgoing = Map<String, int>.from(_selectionQty);
    final outgoingDirty = Set<String>.from(_dirtyPrizeIds);

    _isSavingSelection = true;
    _selectionError = null;
    notifyListeners();

    PrizeSelectionFlushOutcome outcome;
    // Event the basket belongs to: an event switch while the request waits
    // must not write this answer into the next event's basket.
    final sentFor = EventScope.requestEventId;
    bool switchedAway() => EventScope.requestEventId != sentFor;

    try {
      _forgetSaved();
      final saved = await _redemptionRepo.saveSelection(
        outgoing,
        eventId: _requireEventId(),
      );
      if (switchedAway()) {
        _isSavingSelection = false;
        notifyListeners();
        return const PrizeSelectionFlushOutcome.success();
      }
      _selection = saved;
      _rejectedItems = {};

      // Reconcile only if nothing changed since; newer intent wins.
      if (_mapEquals(outgoing, _selectionQty)) {
        _selectionQty = saved.quantityByPrizeId;
      }
      // Clear dirty flags only for prizes untouched since this request.
      for (final id in outgoingDirty) {
        if (_selectionQty[id] == outgoing[id]) {
          _dirtyPrizeIds.remove(id);
        }
      }
      _isSavingSelection = false;
      outcome = const PrizeSelectionFlushOutcome.success();
    } catch (e, st) {
      AppLogger().error('[PrizesProvider] selection save failed', e, st);
      _isSavingSelection = false;
      if (switchedAway()) {
        // The next event's basket is on screen: no rollback, no error.
        notifyListeners();
        return PrizeSelectionFlushOutcome.error(_selectionSaveError);
      }
      // PRIZE_SELECTION_INVALID gets per-item details; others the generic text.
      final items = _invalidItemsOf(e);
      if (items.isNotEmpty) {
        outcome = PrizeSelectionFlushOutcome.invalid(items);
        if (broadcast) _selectionInvalidItems = items;
        _rejectedItems = {for (final item in items) item.prizeId: item};
        _rollBackKeepingReductions();
      } else {
        outcome = PrizeSelectionFlushOutcome.error(_selectionSaveError);
        if (broadcast) _selectionError = _selectionSaveError;
        // Roll back to the last server truth.
        _selectionQty = _selection.quantityByPrizeId;
        _dirtyPrizeIds.clear();
      }
    }

    notifyListeners();
    return outcome;
  }

  /// Back to the last server truth, minus what the user lowered or removed.
  /// The PUT covers the whole basket, so a second invalid prize would
  /// otherwise undo the fix just made to the first.
  void _rollBackKeepingReductions() {
    final wanted = _selectionQty;
    final kept = <String, int>{};
    _dirtyPrizeIds.clear();
    for (final MapEntry(key: id, value: saved)
        in _selection.quantityByPrizeId.entries) {
      final quantity = wanted[id] ?? 0;
      if (quantity >= saved) {
        kept[id] = saved;
        continue;
      }
      _dirtyPrizeIds.add(id);
      if (quantity > 0) kept[id] = quantity;
    }
    _selectionQty = kept;

    // Save the reductions once the rejected part is gone. A basket rejected
    // as is waits for the next tap, so this can't loop.
    if (_dirtyPrizeIds.isNotEmpty &&
        invalidItems.isEmpty &&
        !_mapEquals(kept, wanted)) {
      _scheduleSelectionFlush();
    }
  }

  // Reservation mutation
  /// POST /redemptions/me/reservation — confirms the draft basket.
  /// Returns true on success. Saves any unsaved selection first and stops
  /// if that fails, so the server never confirms an older basket.
  Future<bool> confirmReservation() async {
    if (_confirmingSnapshot) return false;
    if (_selectionDebounce != null ||
        (_dirtyPrizeIds.isNotEmpty && !_isSavingSelection)) {
      final outcome = await flushSelectionForSheet();
      if (!outcome.success) {
        _reservationInvalidItems = outcome.invalidItems;
        _reservationError = outcome.genericError;
        notifyListeners();
        return false;
      }
    }
    _forgetSaved();

    _isMutatingReservation = true;
    _reservationError = null;
    _reservationInvalidItems = null;
    notifyListeners();

    try {
      _reservation = await _redemptionRepo.confirmReservation(
        eventId: _requireEventId(),
      );
      // The basket became the reservation; clear the local mirror.
      _selection = const RedemptionSelectionModel.empty();
      _selectionQty = {};
      _dirtyPrizeIds.clear();
      _rejectedItems = {};
      _isMutatingReservation = false;
      notifyListeners();
      unawaited(AppReviewService.maybeRequestReview());
      return true;
    } catch (e, st) {
      AppLogger().error('[PrizesProvider] confirm reservation failed', e, st);
      _isMutatingReservation = false;
      // Stock or cap changed since the last save: per-item details
      final items = _invalidItemsOf(e);
      if (items.isNotEmpty) {
        _reservationInvalidItems = items;
        _rejectedItems = {for (final item in items) item.prizeId: item};
      } else {
        _reservationError = appL10n().prizesConfirmRequestError;
      }
      notifyListeners();
      return false;
    }
  }

  /// PUT /redemptions/me/reservation with the full item set; quantity 0
  /// removes the line. Returns true on success.
  Future<bool> updateReservationQuantity(String prizeId, int quantity) async {
    if (_confirmingSnapshot) return false;
    final current = _reservation;
    if (current == null) return false;
    _forgetSaved();

    final next = <String, int>{
      for (final item in current.items) item.prizeId: item.quantity,
    };
    if (quantity <= 0) {
      next.remove(prizeId);
    } else {
      next[prizeId] = quantity;
    }

    _isMutatingReservation = true;
    _reservationError = null;
    notifyListeners();

    try {
      if (next.isEmpty) {
        // Removing the last line cancels the reservation (DELETE).
        await _redemptionRepo.cancelReservation(eventId: _requireEventId());
        _reservation = null;
      } else {
        _reservation = await _redemptionRepo.updateReservation(
          next,
          eventId: _requireEventId(),
        );
      }
      _isMutatingReservation = false;
      notifyListeners();
      return true;
    } catch (e, st) {
      if (_isNotFound(e)) {
        // Already gone server-side: the wanted end state, not an error
        AppLogger().info(
          '[PrizesProvider] update reservation: already gone (404)',
        );
        _reservation = null;
        _isMutatingReservation = false;
        notifyListeners();
        return true;
      }
      AppLogger().error('[PrizesProvider] update reservation failed', e, st);
      _isMutatingReservation = false;
      _reservationError = appL10n().prizesUpdateRequestError;
      notifyListeners();
      return false;
    }
  }

  /// DELETE /redemptions/me/reservation?confirmed=true
  Future<bool> cancelReservation() async {
    if (_confirmingSnapshot) return false;
    _forgetSaved();
    _isMutatingReservation = true;
    _reservationError = null;
    notifyListeners();

    try {
      await _redemptionRepo.cancelReservation(eventId: _requireEventId());
      _reservation = null;
      _isMutatingReservation = false;
      notifyListeners();
      return true;
    } catch (e, st) {
      if (_isNotFound(e)) {
        // Already gone server-side: the wanted end state, not an error
        AppLogger().info(
          '[PrizesProvider] cancel reservation: already gone (404)',
        );
        _reservation = null;
        _isMutatingReservation = false;
        notifyListeners();
        return true;
      }
      AppLogger().error('[PrizesProvider] cancel reservation failed', e, st);
      _isMutatingReservation = false;
      _reservationError = appL10n().prizesCancelRequestError;
      notifyListeners();
      return false;
    }
  }

  /// Called by the countdown ticker when the reservation's own timer hits
  /// zero, so the UI drops back to the grid without waiting for a refetch.
  void onReservationExpired() {
    if (_reservation == null) return;
    _reservation = null;
    notifyListeners();
  }

  // Fetch
  /// Public catalog of the selected event; the redemption context, draft and
  /// reservation only when signed in (guests browse with empty defaults).
  Future<void> _fetchAll({bool force = false}) async {
    // No event yet: stay loading; EventScope.sync reloads (isInUse).
    final eventId = EventScope.requestEventId;
    if (eventId == null) return;
    final generation = ++_generation;
    bool isCurrent() => generation == _generation;
    final shown = _loaded && _errorMessage == null && _shown.matches(eventId);
    _isLoading = !shown;
    _errorMessage = null;

    // Snapshot in memory (back on an event): same frame as the switch,
    // before any await. Signed in = an account is set (keys are per
    // account); checked again against the token below.
    final syncSignedIn = ApiCache.instance.account != null;
    final inMemory = (!shown && !force)
        ? _peekSnapshotSync(eventId, syncSignedIn)
        : null;
    if (inMemory != null) {
      _applyAll(inMemory, signedIn: syncSignedIn);
      _confirmingSnapshot = true;
      _isLoading = false;
    }
    notifyListeners();

    try {
      final token = await SecureStorageService.getAccessToken();
      final signedIn = token != null && token.isNotEmpty;
      if (!isCurrent()) return;
      // Restored as signed in but no session: drop the account parts now.
      if (inMemory != null && syncSignedIn && !signedIn) {
        _applyAll([List<PrizeModel>.of(_prizes)], signedIn: false);
        notifyListeners();
      }

      // Saved snapshot first (instant page, no shimmer): only when nothing
      // is shown, all its parts are saved, and they are from today.
      if (!shown && !force && (inMemory == null || syncSignedIn != signedIn)) {
        final snapshot = await _peekSnapshot(eventId, signedIn);
        if (!isCurrent()) return;
        if (snapshot != null) {
          _applyAll(snapshot, signedIn: signedIn);
          _confirmingSnapshot = true;
          _isLoading = false;
          notifyListeners();
        }
      }

      // All in parallel; none depends on another. Always the server (no
      // fresh window; the 10 s request floor applies).
      final results = await Future.wait([
        _prizeRepo.getPrizes(eventId: eventId, force: force),
        if (signedIn) ...[
          _redemptionRepo.getContext(eventId: eventId, force: force),
          _redemptionRepo.getSelection(eventId: eventId, force: force),
          _redemptionRepo.getReservation(eventId: eventId, force: force),
        ],
      ]);
      // An event switch or reset happened meanwhile.
      if (!isCurrent()) return;
      _applyAll(results, signedIn: signedIn);
      _shown.mark(eventId);
      _confirmingSnapshot = false;
      _isLoading = false;
      _errorMessage = null;
    } catch (e, st) {
      if (!isCurrent()) return;
      AppLogger().error('[PrizesProvider] load failed', e, st);
      _isLoading = false;
      if (_confirmingSnapshot) {
        // The saved snapshot stays and the buttons unlock; the server
        // still checks every action.
        _confirmingSnapshot = false;
      } else {
        // Fail-soft: _loaded means "attempted", not "succeeded".
        _loaded = true;
        _stampToday();
        _errorMessage = appL10n().prizesLoadError;
      }
    }

    notifyListeners();
  }

  /// Saved catalog (plus the signed-in parts) in network-result order;
  /// null unless every part was saved today.
  Future<List<Object?>?> _peekSnapshot(String eventId, bool signedIn) async {
    final parts = await Future.wait<Cached<Object?>?>([
      _prizeRepo.peekPrizes(eventId: eventId),
      if (signedIn) ...[
        _redemptionRepo.peekContext(eventId: eventId),
        _redemptionRepo.peekSelection(eventId: eventId),
        _redemptionRepo.peekReservation(eventId: eventId),
      ],
    ]);
    return _snapshotOf(parts);
  }

  /// [_peekSnapshot] from memory only (no await).
  List<Object?>? _peekSnapshotSync(String eventId, bool signedIn) =>
      _snapshotOf(<Cached<Object?>?>[
        _prizeRepo.peekPrizesSync(eventId: eventId),
        if (signedIn) ...[
          _redemptionRepo.peekContextSync(eventId: eventId),
          _redemptionRepo.peekSelectionSync(eventId: eventId),
          _redemptionRepo.peekReservationSync(eventId: eventId),
        ],
      ]);

  /// The parts' data, or null unless every part is saved and from today.
  static List<Object?>? _snapshotOf(List<Cached<Object?>?> parts) {
    final today = _today();
    for (final part in parts) {
      if (part == null) return null;
      final saved = part.savedAt.toLocal();
      if (DateTime(saved.year, saved.month, saved.day) != today) return null;
    }
    return [for (final part in parts) part!.data];
  }

  /// [results]: catalog, then (signed in) context, selection, reservation.
  void _applyAll(List<Object?> results, {required bool signedIn}) {
    _prizes
      ..clear()
      ..addAll(results[0] as List<PrizeModel>);
    if (signedIn) {
      _context = results[1] as RedemptionContextModel;
      _selection = results[2] as RedemptionSelectionModel;
      _reservation = results[3] as RedemptionReservationModel?;
    } else {
      _context = const RedemptionContextModel.empty();
      _selection = const RedemptionSelectionModel.empty();
      _reservation = null;
    }

    // Seed from server truth; drop any stale pending write.
    _selectionDebounce?.cancel();
    _selectionDebounce = null;
    _selectionQty = _selection.quantityByPrizeId;
    _dirtyPrizeIds.clear();
    _rejectedItems = {};

    _loaded = true;
    _stampToday();
  }

  /// A redemption change is on its way: the saved snapshot must not bring
  /// back the earlier points or basket. The selected event's only.
  void _forgetSaved() => unawaited(
    RedemptionRepository.forgetSaved(eventId: EventScope.requestEventId),
  );

  // Utils
  static String get _selectionSaveError => appL10n().prizesSaveSelectionError;

  static AppError? _appErrorOf(Object e) =>
      e is DioException && e.error is AppError ? e.error as AppError : null;

  /// PRIZE_SELECTION_INVALID details of [e]; empty for any other error.
  static List<PrizeSelectionInvalidItem> _invalidItemsOf(Object e) {
    final error = _appErrorOf(e);
    if (error?.code != AppErrorCode.prizeSelectionInvalid) return const [];
    return PrizeSelectionInvalidItem.listFromDetails(error!.details);
  }

  static bool _isNotFound(Object e) =>
      _appErrorOf(e)?.code == AppErrorCode.resourceNotFound;

  bool _mapEquals(Map<String, int> a, Map<String, int> b) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }

  @override
  void dispose() {
    _selectionDebounce?.cancel();
    _midnightTimer?.cancel();
    if (_observingLifecycle) WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
