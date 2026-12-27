import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:fwz/core/services/analytics/analytics_dispatcher.dart';

class TicketsAnalytics {
  TicketsAnalytics._();

  static const String _ticketPageViewed = 'ticket_page_viewed';
  static const String _ticketDetailOpened = 'ticket_detail_opened';
  static const String _ticketAddedToCart = 'ticket_added_to_cart';
  static const String _ticketRemovedFromCart = 'ticket_removed_from_cart';

  /// User opened the Tickets page.
  static Future<void> logTicketPageViewed() =>
      AnalyticsDispatcher.capture(_ticketPageViewed);

  /// User opened the detail sheet for a ticket.
  static Future<void> logTicketDetailOpened({
    required String ticketId,
    required String ticketName,
    required String tierId,
    required String tierName,
    required double price,
    required String currency,
  }) => AnalyticsDispatcher.capture(_ticketDetailOpened, <String, Object>{
    'ticket_id': ticketId,
    'ticket_name': ticketName,
    'tier_id': tierId,
    'tier_name': tierName,
    'price': price,
    'currency': currency,
  });

  /// User added a ticket unit to the cart from the Tickets page.
  static Future<void> logTicketAddedToCart({
    required String ticketId,
    required String ticketName,
    required String tierId,
    required String tierName,
    required double price,
    required String currency,
    required int quantityAfter,
  }) async {
    try {
      await AnalyticsDispatcher.analytics.logAddToCart(
        currency: currency,
        value: price,
        items: [
          AnalyticsEventItem(
            itemId: ticketId,
            itemName: ticketName,
            itemCategory: tierName,
            price: price,
            quantity: quantityAfter,
          ),
        ],
      );
    } catch (_) {}
    // Custom event (Firebase + PostHog)
    await AnalyticsDispatcher.capture(_ticketAddedToCart, <String, Object>{
      'ticket_id': ticketId,
      'ticket_name': ticketName,
      'tier_id': tierId,
      'tier_name': tierName,
      'price': price,
      'currency': currency,
      'quantity_after': quantityAfter,
    });
  }

  /// User removed a ticket unit from the Tickets page stepper.
  static Future<void> logTicketRemovedFromCart({
    required String ticketId,
    required String ticketName,
    required String tierId,
    required String tierName,
    required double price,
    required String currency,
    required int quantityAfter,
  }) async {
    try {
      await AnalyticsDispatcher.analytics.logRemoveFromCart(
        currency: currency,
        value: price,
        items: [
          AnalyticsEventItem(
            itemId: ticketId,
            itemName: ticketName,
            itemCategory: tierName,
            price: price,
            quantity: quantityAfter,
          ),
        ],
      );
    } catch (_) {}
    await AnalyticsDispatcher.capture(_ticketRemovedFromCart, <String, Object>{
      'ticket_id': ticketId,
      'ticket_name': ticketName,
      'tier_id': tierId,
      'tier_name': tierName,
      'price': price,
      'currency': currency,
      'quantity_after': quantityAfter,
    });
  }
}
