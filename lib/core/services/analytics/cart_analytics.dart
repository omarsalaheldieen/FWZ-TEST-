import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:fwz/core/services/analytics/analytics_dispatcher.dart';

class CartAnalytics {
  CartAnalytics._();

  static const String _cartViewed = 'cart_viewed';
  static const String _cartCheckoutStarted = 'cart_checkout_started';
  static const String _cartItemAdded = 'cart_item_added';
  static const String _cartItemRemoved = 'cart_item_removed';

  /// User opened the Cart page.
  static Future<void> logCartViewed({
    required int itemCount,
    required double subtotal,
    required String currency,
  }) async {
    try {
      await AnalyticsDispatcher.analytics.logViewCart(
        currency: currency,
        value: subtotal,
      );
    } catch (_) {}
    await AnalyticsDispatcher.capture(_cartViewed, <String, Object>{
      'item_count': itemCount,
      'subtotal': subtotal,
      'currency': currency,
    });
  }

  /// User tapped "Proceed to Checkout".
  static Future<void> logCartCheckoutStarted({
    required int itemCount,
    required double subtotal,
    required String currency,
  }) async {
    try {
      await AnalyticsDispatcher.analytics.logBeginCheckout(
        currency: currency,
        value: subtotal,
      );
    } catch (_) {}
    await AnalyticsDispatcher.capture(_cartCheckoutStarted, <String, Object>{
      'item_count': itemCount,
      'subtotal': subtotal,
      'currency': currency,
    });
  }

  /// User added one unit to the cart from the Cart page (+) stepper.
  static Future<void> logCartItemAdded({
    required String ticketId,
    required String ticketName,
    required String tierName,
    required double unitPrice,
    required String currency,
    required int quantityAfter,
  }) async {
    try {
      await AnalyticsDispatcher.analytics.logAddToCart(
        currency: currency,
        value: unitPrice,
        items: [
          AnalyticsEventItem(
            itemId: ticketId,
            itemName: ticketName,
            itemCategory: tierName,
            price: unitPrice,
            quantity: quantityAfter,
          ),
        ],
      );
    } catch (_) {}
    await AnalyticsDispatcher.capture(_cartItemAdded, <String, Object>{
      'ticket_id': ticketId,
      'ticket_name': ticketName,
      'tier_name': tierName,
      'unit_price': unitPrice,
      'currency': currency,
      'quantity_after': quantityAfter,
    });
  }

  /// User removed one unit from the Cart page (-/trash) stepper.
  static Future<void> logCartItemRemoved({
    required String ticketId,
    required String ticketName,
    required String tierName,
    required double unitPrice,
    required String currency,
    required int quantityAfter,
  }) async {
    try {
      await AnalyticsDispatcher.analytics.logRemoveFromCart(
        currency: currency,
        value: unitPrice,
        items: [
          AnalyticsEventItem(
            itemId: ticketId,
            itemName: ticketName,
            itemCategory: tierName,
            price: unitPrice,
            quantity: quantityAfter,
          ),
        ],
      );
    } catch (_) {}
    await AnalyticsDispatcher.capture(_cartItemRemoved, <String, Object>{
      'ticket_id': ticketId,
      'ticket_name': ticketName,
      'tier_name': tierName,
      'unit_price': unitPrice,
      'currency': currency,
      'quantity_after': quantityAfter,
    });
  }
}
