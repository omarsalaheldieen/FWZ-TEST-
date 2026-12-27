import 'package:fwz/core/cache/cache_first_load.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/core/utils/app_l10n.dart';
import 'package:fwz/data/models/order/order_model.dart';
import 'package:fwz/data/repositories/order_repository.dart';
import 'package:material_ui/material_ui.dart';

enum OrderLoadState { loading, success, error }

/// Order history list state.
class MyOrdersViewModel extends ChangeNotifier {
  MyOrdersViewModel() {
    WidgetsBinding.instance.addPostFrameCallback((_) => load());
  }

  OrderLoadState _state = OrderLoadState.loading;
  OrderLoadState get state => _state;

  bool get isLoading => _state == OrderLoadState.loading;
  bool get hasError => _state == OrderLoadState.error;
  bool get hasData => _state == OrderLoadState.success;

  List<OrderSummaryModel> _orders = [];
  String _query = '';
  String get query => _query;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _mounted = true;

  /// First open: the saved list at once, then the server's. [force]
  /// always asks the server and keeps the list shown.
  Future<void> load({bool force = false}) async {
    if (!_mounted) return;
    final shown = _state == OrderLoadState.success;
    if (!shown) {
      _state = OrderLoadState.loading;
      _errorMessage = null;
      notifyListeners();
    }

    final repo = OrderRepository.instance;
    await loadCacheFirst<OrderListResponse>(
      peek: repo.peekMyOrders,
      fetch: (force) => repo.getMyOrders(force: force),
      hasData: shown,
      isCurrent: () => _mounted,
      force: force,
      apply: (res, {required fromCache}) {
        _orders = res.orders;
        _state = OrderLoadState.success;
        notifyListeners();
      },
      onError: (e, st, {required hadData}) {
        AppLogger().error('[MyOrdersViewModel] load failed', e, st);
        if (hadData) return; // the shown list stays
        _errorMessage = appL10n().ordersLoadError;
        _state = OrderLoadState.error;
        notifyListeners();
      },
    );
  }

  void setQuery(String q) {
    _query = q;
    notifyListeners();
  }

  List<OrderSummaryModel> get filteredOrders {
    if (_query.trim().isEmpty) return _orders;
    final lq = _query.toLowerCase();
    return _orders.where((o) {
      return o.orderNumber.toLowerCase().contains(lq);
    }).toList();
  }

  @override
  void dispose() {
    _mounted = false;
    super.dispose();
  }
}
