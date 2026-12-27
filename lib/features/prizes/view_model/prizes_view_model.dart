import 'package:fwz/core/app/providers/prizes_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/eligibility/settle_once_mixin.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:fwz/data/models/prize/prize_model.dart';
import 'package:fwz/data/models/prize/prize_selection_invalid_item.dart';
import 'package:fwz/data/models/prize/redemption_model.dart';
import 'package:fwz/features/prizes/model/prize_card_state.dart';
import 'package:fwz/features/prizes/model/prize_eligibility.dart';
import 'package:material_ui/material_ui.dart';

/// Thin layer over PrizesProvider: page-local search (GET /prizes has no
/// search), banner conditions and per-card state. Loads after first frame.
class PrizesViewModel extends ChangeNotifier with SettleOnceMixin {
  final PrizesProvider _provider;

  PrizesViewModel({required PrizesProvider provider}) : _provider = provider {
    // Never fetch inside build()
    WidgetsBinding.instance.addPostFrameCallback((_) => _provider.load());
    // Settle detection (SettleOnceMixin) for the eligibility log
    _provider.addListener(handleWatchedProviderChange);
    // Repaint when a check-in lands while open (cardStateFor reads it)
    UserTicketsProvider.instance.addListener(handleWatchedProviderChange);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Usually already loaded by AppBootstrap; a safe no-op then
      UserTicketsProvider.instance.load();
    });
  }

  @override
  void onSettled() => _logEligibilitySummary();

  /// One log line per prize, once per settle: the client tierLocked result
  /// next to the server's isEligible, plus the cap fields.
  void _logEligibilitySummary() {
    if (_provider.prizes.isEmpty) return;
    final userTickets = UserTicketsProvider.instance;
    final owned = userTickets.usedTicketTypeLabelsToday;
    for (final p in _provider.prizes) {
      final tierLocked = p.isTierLockedFor(userTickets);
      log.info(
        '[PrizesEligibility] "${p.title}" requires '
        '${p.ticketTypes.map((t) => '${t.title}/${t.id}').toList()}, '
        'user owns today $owned → tierLocked=$tierLocked '
        '(serverEligible=${p.isEligible}), maxPerUser=${p.maxPerUser}, '
        'myQuantity=${p.myQuantity}, mySource=${p.mySource}, '
        'isMaxedOut=${p.isMaxedOut}, resolvedState=${cardStateFor(p)}',
      );
    }
  }

  @override
  void dispose() {
    _provider.removeListener(handleWatchedProviderChange);
    UserTicketsProvider.instance.removeListener(handleWatchedProviderChange);
    super.dispose();
  }

  // Search (client-side)
  String _query = '';
  String get query => _query;

  void setQuery(String value) {
    final next = value.trim();
    if (next == _query) return;
    _query = next;
    notifyListeners();
  }

  // Pass-through state
  /// Also true before the first request starts, so the tab shows its
  /// shimmer instead of flashing the empty state.
  @override
  bool get isLoading =>
      _provider.isLoading || (!_provider.hasData && !_provider.hasError);
  bool get hasError => _provider.hasError;
  String? get errorMessage => _provider.errorMessage;

  int get balance => _provider.balance;
  bool get canRedeem => _provider.canRedeem;
  RedemptionContextModel get redemptionContext => _provider.redemptionContext;

  /// The user's tier title, for the header pill.
  String? get ticketTypeTitle => _provider.redemptionContext.ticketType?.title;

  /// The tier's icon color (RedemptionTicketTypeRef.color).
  Color? get ticketIconColor => _provider.redemptionContext.ticketType?.color;

  int get selectedUnitCount => _provider.selectedUnitCount;
  int get selectedPointsTotal => _provider.selectedPointsTotal;
  bool get isSavingSelection => _provider.isSavingSelection;

  /// Per-prize pending flag, so only the tapped card spins.
  bool isPrizeSelectionPending(String prizeId) =>
      _provider.isPrizeSelectionPending(prizeId);

  /// Balance minus the draft cost, updated on the tap itself (clamped at 0).
  int get remainingBalance =>
      (balance - selectedPointsTotal) < 0 ? 0 : balance - selectedPointsTotal;

  /// Pending from the tap through the save (see PrizesProvider).
  bool get isSelectionPending => _provider.isSelectionPending;
  String? get selectionError => _provider.selectionError;

  /// Per-item save failures for the invalid-selection sheet.
  List<PrizeSelectionInvalidItem>? get selectionInvalidItems =>
      _provider.selectionInvalidItems;
  void clearSelectionInvalidItems() => _provider.clearSelectionInvalidItems();

  /// Basket lines that can't be redeemed, for the card marks and the alert.
  List<PrizeSelectionInvalidItem> get invalidItems => _provider.invalidItems;
  PrizeSelectionInvalidItem? invalidItemFor(String prizeId) =>
      _provider.invalidItemFor(prizeId);

  /// Title for the invalid-selection sheet ('' when unknown).
  String prizeTitleFor(String prizeId) =>
      _provider.prizeById(prizeId)?.title ?? '';

  RedemptionReservationModel? get reservation => _provider.reservation;

  /// The tab shows the confirmed-request screen instead of the grid.
  bool get hasActiveReservation => _provider.hasActiveReservation;

  bool get isMutatingReservation => _provider.isMutatingReservation;
  String? get reservationError => _provider.reservationError;

  // Derived
  List<PrizeModel> get allPrizes => _provider.prizes;

  /// Case-insensitive title match (no server-side search).
  List<PrizeModel> get filteredPrizes {
    if (_query.isEmpty) return allPrizes;
    final q = _query.toLowerCase();
    return allPrizes.where((p) => p.title.toLowerCase().contains(q)).toList();
  }

  /// The catalog itself is empty, as opposed to a search matching nothing.
  bool get isCatalogEmpty => allPrizes.isEmpty;
  bool get isSearchEmpty => _query.isNotEmpty && filteredPrizes.isEmpty;

  /// Amber banner: the remaining balance can't cover the cheapest prize the
  /// user could actually claim (client tier check, not isRedeemable).
  bool get showNotEnoughPointsBanner {
    final claimable = allPrizes.where(_isTrulyRedeemable);
    if (claimable.isEmpty) return false;
    final cheapest = claimable
        .map((p) => p.requiredPoints)
        .reduce((a, b) => a < b ? a : b);
    return remainingBalance < cheapest;
  }

  /// Like PrizeModel.isRedeemable, but with the client-side tier check.
  bool _isTrulyRedeemable(PrizeModel p) =>
      p.isActive &&
      !p.isSoldOut &&
      !p.isOutOfStock &&
      !p.isTierLockedFor(UserTicketsProvider.instance) &&
      !p.isMaxedOut;

  /// The server says no redemptions now; any reasonCode blocks (the codes
  /// aren't confirmed, so unknown ones fail safe).
  bool get isRedemptionBlocked =>
      !_provider.canRedeem || _provider.redemptionContext.reasonCode != null;

  int quantityOf(String prizeId) => _provider.quantityOf(prizeId);

  /// One more unit fits the balance (dims the grid's "+" when false).
  bool canAffordOneMore(PrizeModel prize) =>
      balance >= selectedPointsTotal + prize.requiredPoints;

  PrizeCardState cardStateFor(PrizeModel prize) => prizeCardStateFor(
    isInvalid: invalidItemFor(prize.id) != null,
    // Out of stock counts as sold out, even before the server flag flips
    isSoldOut: prize.isSoldOut || prize.isOutOfStock,
    // Client-side tier check, not the server's isEligible
    isEligible: !prize.isTierLockedFor(UserTicketsProvider.instance),
    isMaxedOut: prize.isMaxedOut,
    hasCheckedInToday: hasCheckedInToday,
    quantity: quantityOf(prize.id),
  );

  /// UserTicketsProvider.hasAnyUsedTicketToday; drives browseOnly.
  bool get hasCheckedInToday =>
      UserTicketsProvider.instance.hasAnyUsedTicketToday;

  // Actions
  void increment(String prizeId) => _provider.increment(prizeId);
  void decrement(String prizeId) => _provider.decrement(prizeId);
  void setQuantity(String prizeId, int qty) =>
      _provider.setQuantity(prizeId, qty);

  /// Reloads prizes and today's tickets concurrently, so a mid-session
  /// check-in is picked up.
  Future<void> refresh() => Future.wait([
    _provider.reload(),
    UserTicketsProvider.instance.reloadToday(),
  ]);

  /// Force-lands any debounced selection write. Awaited before opening the
  /// request screen so it never renders a basket the server hasn't seen.
  Future<void> flushSelection() => _provider.flushPendingSelection();

  Future<bool> confirmReservation() => _provider.confirmReservation();
  Future<bool> cancelReservation() => _provider.cancelReservation();
  Future<bool> updateReservationQuantity(String prizeId, int qty) =>
      _provider.updateReservationQuantity(prizeId, qty);
  void onReservationExpired() => _provider.onReservationExpired();
}
