import 'package:fwz/core/utils/api_price.dart';
import 'package:fwz/data/models/ticket/ticket_api_model.dart';
import 'package:fwz/data/models/ticket/user_ticket_model.dart';

// Ticket summary (source and target)
class TicketSwitchTicketSummary {
  /// Owned ticket instance id; only set on `sourceTicket`.
  final String? userTicketId;
  final String ticketId;
  final String eventId;
  final String eventDayId;
  final String name;
  final String type;
  final String price;
  final String currency;

  const TicketSwitchTicketSummary({
    this.userTicketId,
    required this.ticketId,
    required this.eventId,
    required this.eventDayId,
    required this.name,
    required this.type,
    required this.price,
    required this.currency,
  });

  factory TicketSwitchTicketSummary.fromJson(Map<String, dynamic> json) {
    return TicketSwitchTicketSummary(
      userTicketId: json['userTicketId'] as String?,
      ticketId: json['ticketId'] as String? ?? '',
      eventId: json['eventId'] as String? ?? '',
      eventDayId: json['eventDayId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      // Some tier names arrive with a trailing space (e.g. "VIP ").
      type: (json['type'] as String? ?? '').trim(),
      price: apiPriceString(json['price']),
      currency: json['currency'] as String? ?? 'EGP',
    );
  }
}

// Price block (shared by quote and confirm)
class TicketSwitchPriceModel {
  final String sourceOriginalPrice;
  final String targetTicketPrice;
  final String priceDifference;
  final String currency;
  final bool requiresPayment;
  final int amountMinor;

  const TicketSwitchPriceModel({
    required this.sourceOriginalPrice,
    required this.targetTicketPrice,
    required this.priceDifference,
    required this.currency,
    required this.requiresPayment,
    required this.amountMinor,
  });

  factory TicketSwitchPriceModel.fromJson(Map<String, dynamic> json) {
    return TicketSwitchPriceModel(
      sourceOriginalPrice: apiPriceString(json['sourceOriginalPrice']),
      targetTicketPrice: apiPriceString(json['targetTicketPrice']),
      priceDifference: apiPriceString(json['priceDifference']),
      currency: json['currency'] as String? ?? 'EGP',
      requiresPayment: json['requiresPayment'] as bool? ?? false,
      amountMinor: (json['amountMinor'] as num?)?.toInt() ?? 0,
    );
  }
}

// POST /user-tickets/:id/switch/quote
class TicketSwitchQuoteResponse {
  final TicketSwitchTicketSummary sourceTicket;
  final TicketSwitchTicketSummary targetTicket;
  final TicketSwitchPriceModel price;

  const TicketSwitchQuoteResponse({
    required this.sourceTicket,
    required this.targetTicket,
    required this.price,
  });

  factory TicketSwitchQuoteResponse.fromJson(Map<String, dynamic> json) {
    return TicketSwitchQuoteResponse(
      sourceTicket: TicketSwitchTicketSummary.fromJson(
        json['sourceTicket'] as Map<String, dynamic>? ?? {},
      ),
      targetTicket: TicketSwitchTicketSummary.fromJson(
        json['targetTicket'] as Map<String, dynamic>? ?? {},
      ),
      price: TicketSwitchPriceModel.fromJson(
        json['price'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

// GET /user-tickets/:id/switch/options
/// The source ticket plus the server-filtered tickets it can switch to.
class UserTicketSwitchOptionsResponse {
  final BrowseTicketModel sourceTicket;
  final List<BrowseTicketModel> options;

  const UserTicketSwitchOptionsResponse({
    required this.sourceTicket,
    required this.options,
  });

  factory UserTicketSwitchOptionsResponse.fromJson(Map<String, dynamic> json) {
    return UserTicketSwitchOptionsResponse(
      sourceTicket: BrowseTicketModel.fromJson(
        json['sourceTicket'] as Map<String, dynamic>? ?? {},
      ),
      options: (json['options'] as List<dynamic>? ?? [])
          .map((e) => BrowseTicketModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

// Payment credentials (only when requiresPayment)
class TicketSwitchPaymentModel {
  final String? redirectUrl;
  final String orderMerchantRef;
  final String? providerOrderRef;
  final String? providerIntentionRef;
  final String? paymentClientSecret;
  final String? paymentPublicKey;
  final String? expiresAt;

  const TicketSwitchPaymentModel({
    this.redirectUrl,
    required this.orderMerchantRef,
    this.providerOrderRef,
    this.providerIntentionRef,
    this.paymentClientSecret,
    this.paymentPublicKey,
    this.expiresAt,
  });

  factory TicketSwitchPaymentModel.fromJson(Map<String, dynamic> json) {
    return TicketSwitchPaymentModel(
      redirectUrl: json['redirectUrl'] as String?,
      orderMerchantRef: json['orderMerchantRef'] as String? ?? '',
      providerOrderRef: json['providerOrderRef'] as String?,
      providerIntentionRef: json['providerIntentionRef'] as String?,
      paymentClientSecret: json['paymentClientSecret'] as String?,
      paymentPublicKey: json['paymentPublicKey'] as String?,
      expiresAt: json['expiresAt'] as String?,
    );
  }
}

// POST /user-tickets/:id/switch
class TicketSwitchConfirmResponse {
  final String status;
  final String orderId;

  /// The payment branch flag; don't infer it from priceDifference == 0.
  final bool requiresPayment;
  final UserTicketModel? sourceUserTicket;
  final UserTicketModel? newUserTicket;
  final TicketSwitchPaymentModel? payment;
  final TicketSwitchPriceModel price;

  const TicketSwitchConfirmResponse({
    required this.status,
    required this.orderId,
    required this.requiresPayment,
    this.sourceUserTicket,
    this.newUserTicket,
    this.payment,
    required this.price,
  });

  factory TicketSwitchConfirmResponse.fromJson(Map<String, dynamic> json) {
    UserTicketModel? tryParseUserTicket(dynamic raw) {
      if (raw is! Map<String, dynamic>) return null;
      try {
        return UserTicketModel.fromJson(raw);
      } catch (_) {
        // Unconfirmed shape; never crash the switch flow over display data.
        return null;
      }
    }

    return TicketSwitchConfirmResponse(
      status: json['status'] as String? ?? '',
      orderId: json['orderId'] as String? ?? '',
      requiresPayment: json['requiresPayment'] as bool? ?? false,
      sourceUserTicket: tryParseUserTicket(json['sourceUserTicket']),
      newUserTicket: tryParseUserTicket(json['newUserTicket']),
      payment: json['payment'] is Map<String, dynamic>
          ? TicketSwitchPaymentModel.fromJson(
              json['payment'] as Map<String, dynamic>,
            )
          : null,
      price: TicketSwitchPriceModel.fromJson(
        json['price'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}
