import 'package:fwz/core/app/providers/raffles_provider.dart';
import 'package:fwz/data/models/raffle/raffle_model.dart';
import 'package:material_ui/material_ui.dart';

/// RaffleDetailSheet's fetch and apply (like ActivationDetailViewModel);
/// errors go back raw for the view to localize.
class RaffleDetailViewModel extends ChangeNotifier {
  final String raffleId;
  final RafflesProvider _provider;

  RaffleDetailViewModel({required this.raffleId, RafflesProvider? provider})
    : _provider = provider ?? RafflesProvider.instance {
    _load();
  }

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  bool _hasError = false;
  bool get hasError => _hasError;

  RaffleModel? _raffle;
  RaffleModel? get raffle => _raffle;
  bool get hasData => _raffle != null;

  bool _isApplying = false;
  bool get isApplying => _isApplying;

  Future<void> _load() async {
    try {
      final fetched = await _provider.fetchDetail(raffleId);
      _raffle = fetched;
      _isLoading = false;
      _hasError = false;
    } catch (_) {
      _isLoading = false;
      _hasError = true;
    }
    notifyListeners();
  }

  /// POST /raffles/:id/apply, not fail-soft. Null on success ([raffle] is
  /// updated); otherwise the raw error for the view to map.
  Future<Object?> apply() async {
    if (_isApplying) return null;
    _isApplying = true;
    notifyListeners();

    try {
      final updated = await _provider.apply(raffleId);
      _raffle = updated;
      _isApplying = false;
      notifyListeners();
      return null;
    } catch (e) {
      _isApplying = false;
      notifyListeners();
      return e;
    }
  }
}
