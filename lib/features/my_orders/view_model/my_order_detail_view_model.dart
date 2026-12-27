import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/core/utils/app_l10n.dart';
import 'package:fwz/data/models/order/order_model.dart';
import 'package:fwz/data/repositories/order_repository.dart';
import 'package:fwz/features/my_orders/view_model/my_orders_view_model.dart';
import 'package:material_ui/material_ui.dart';

class MyOrderDetailViewModel extends ChangeNotifier {
  MyOrderDetailViewModel({required this.orderId}) {
    WidgetsBinding.instance.addPostFrameCallback((_) => load());
  }

  final String orderId;

  OrderLoadState _state = OrderLoadState.loading;
  OrderLoadState get state => _state;

  bool get isLoading => _state == OrderLoadState.loading;
  bool get hasError => _state == OrderLoadState.error;
  bool get hasData => _state == OrderLoadState.success;

  OrderDetailModel? _order;
  OrderDetailModel? get order => _order;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _mounted = true;

  Future<void> load() async {
    if (!_mounted) return;
    _state = OrderLoadState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await OrderRepository.instance.getOrderById(orderId);
      if (!_mounted) return;
      _order = res;
      _state = OrderLoadState.success;
    } catch (e, st) {
      if (!_mounted) return;
      AppLogger().error('[MyOrderDetailViewModel] load failed', e, st);
      _errorMessage = appL10n().orderDetailsLoadError;
      _state = OrderLoadState.error;
    }

    if (_mounted) notifyListeners();
  }

  Future<void> retry() => load();

  @override
  void dispose() {
    _mounted = false;
    super.dispose();
  }
}
