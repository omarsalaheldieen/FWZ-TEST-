import 'package:fwz/core/app/providers/activations_provider.dart';
import 'package:fwz/core/app/providers/participation_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/eligibility/settle_once_mixin.dart';
import 'package:fwz/core/eligibility/ticket_eligibility_load_gate.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:fwz/data/models/activation/activation_model.dart';
import 'package:fwz/features/activations/model/activation_eligibility.dart';
import 'package:fwz/features/activations/model/activation_sort.dart';
import 'package:material_ui/material_ui.dart';

/// Activations page state: the provider's catalog plus a platform filter,
/// a sort and a client-side name search.
class ActivationsViewModel extends ChangeNotifier with SettleOnceMixin {
  final ActivationsProvider _provider;

  ActivationsViewModel({required ActivationsProvider provider})
    : _provider = provider {
    // SettleOnceMixin handles the loading→settled transition.
    _provider.addListener(handleWatchedProviderChange);
    UserTicketsProvider.instance.addListener(handleWatchedProviderChange);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider.load();
      // Usually already loading from bootstrap; a no-op fallback.
      UserTicketsProvider.instance.load();
    });
  }

  @override
  void onSettled() => _logEligibilitySummary();

  /// Logs each activation's lock state once per settle.
  void _logEligibilitySummary() {
    if (_provider.activations.isEmpty) return;
    final userTickets = UserTicketsProvider.instance;
    final owned = userTickets.usedTicketTypeLabelsToday;
    for (final a in _provider.activations) {
      final locked = a.isLockedFor(userTickets);
      log.info(
        '[ActivationEligibility] "${a.name}" requires '
        '${a.ticketTypes.map((t) => '${t.title}/${t.id}').toList()}, '
        'user owns today $owned → locked=$locked',
      );
    }
  }

  @override
  void dispose() {
    _provider.removeListener(handleWatchedProviderChange);
    UserTicketsProvider.instance.removeListener(handleWatchedProviderChange);
    super.dispose();
  }

  // Provider passthrough. Also waits for today's tickets to settle, so cards
  // never flash unlocked before eligibility data lands.
  @override
  bool get isLoading => TicketEligibilityLoadGate.isSettling(
    catalogIsLoading: _provider.isLoading,
    catalogHasData: _provider.hasData,
    catalogHasError: _provider.hasError,
  );
  bool get hasError => _provider.hasError;
  String? get errorMessage => _provider.errorMessage;

  Future<void> reload() => Future.wait([
    // Catalog + today's tickets (eligibility) + participations, concurrently
    _provider.refresh(),
    UserTicketsProvider.instance.reloadToday(),
    ParticipationProvider.instance.reload(),
  ]);

  // Platform filter
  String? _selectedPlatform;
  String? get selectedPlatform => _selectedPlatform;

  /// Distinct platforms in the current catalog, in first-seen order.
  List<String> get availablePlatforms {
    final seen = <String>{};
    final result = <String>[];
    for (final a in [
      ..._provider.featuredActivations,
      ..._provider.activations,
    ]) {
      if (a.platform.isEmpty) continue;
      if (seen.add(a.platform)) result.add(a.platform);
    }
    return result;
  }

  /// Toggleable — tapping the already-selected platform clears back to
  /// "all platforms".
  void selectPlatform(String? platform) {
    final next = _selectedPlatform == platform ? null : platform;
    if (_selectedPlatform == next) return;
    _selectedPlatform = next;
    notifyListeners();
  }

  List<ActivationModel> _applyPlatform(List<ActivationModel> source) {
    if (_selectedPlatform == null) return source;
    return source.where((a) => a.platform == _selectedPlatform).toList();
  }

  // Sort
  ActivationSortField? _sortField;
  ActivationSortField? get sortField => _sortField;

  ActivationSortDirection _winPointsDirection =
      ActivationSortDirection.highToLow;
  ActivationSortDirection get winPointsDirection => _winPointsDirection;

  ActivationSortDirection _waitQueueDirection =
      ActivationSortDirection.highToLow;
  ActivationSortDirection get waitQueueDirection => _waitQueueDirection;

  /// Makes [field] the active sort; tapping the current pill clears it.
  void applySort(ActivationSortField field, ActivationSortDirection direction) {
    final isCurrentSelection =
        _sortField == field &&
        (field == ActivationSortField.winPoints
            ? _winPointsDirection == direction
            : _waitQueueDirection == direction);
    if (isCurrentSelection) {
      _sortField = null;
      notifyListeners();
      return;
    }
    if (field == ActivationSortField.winPoints) {
      _winPointsDirection = direction;
    } else {
      _waitQueueDirection = direction;
    }
    _sortField = field;
    notifyListeners();
  }

  List<ActivationModel> _applySort(List<ActivationModel> source) {
    if (_sortField == null) return source;
    final sorted = [...source];
    int compareInt(int a, int b, ActivationSortDirection dir) =>
        dir == ActivationSortDirection.highToLow
        ? b.compareTo(a)
        : a.compareTo(b);
    sorted.sort((a, b) {
      return _sortField == ActivationSortField.winPoints
          ? compareInt(a.winScore, b.winScore, _winPointsDirection)
          : compareInt(a.queueCount, b.queueCount, _waitQueueDirection);
    });
    return sorted;
  }

  // Search (client-side, by name)
  String _query = '';
  String get query => _query;

  void updateQuery(String value) {
    _query = value;
    notifyListeners();
  }

  List<ActivationModel> _applySearch(List<ActivationModel> source) {
    if (_query.trim().isEmpty) return source;
    final q = _query.trim().toLowerCase();
    return source.where((a) => a.name.toLowerCase().contains(q)).toList();
  }

  /// Featured hero cards: active only → search → platform → sort.
  List<ActivationModel> get featured => _applySort(
    _applyPlatform(
      _applySearch(
        _provider.featuredActivations.where((a) => a.isActive).toList(),
      ),
    ),
  );

  /// The full catalog — rendered as the 2-column grid.
  List<ActivationModel> get all =>
      _applySort(_applyPlatform(_applySearch(_provider.activations)));

  bool get isEmpty =>
      !isLoading && !hasError && featured.isEmpty && all.isEmpty;
}
