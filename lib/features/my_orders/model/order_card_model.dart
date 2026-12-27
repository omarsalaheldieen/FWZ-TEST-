import 'package:fwz/data/models/order/order_model.dart';

/// Order list card data, built from OrderSummaryModel.
class OrderCardModel {
  final String id;
  final String orderNumber;
  final String formattedTotal;
  final String formattedDate;
  final int itemCount;
  final String status;

  const OrderCardModel({
    required this.id,
    required this.orderNumber,
    required this.formattedTotal,
    required this.formattedDate,
    required this.itemCount,
    required this.status,
  });

  factory OrderCardModel.from(OrderSummaryModel order, String locale) {
    return OrderCardModel(
      id: order.id,
      orderNumber: order.orderNumber,
      formattedTotal: order.formattedTotal,
      formattedDate: order.formattedDate(locale),
      itemCount: order.itemCount,
      status: order.status,
    );
  }
}
