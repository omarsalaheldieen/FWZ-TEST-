import 'package:dio/dio.dart';
import 'package:fwz/core/cache/cached_resource.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/data/models/ticket/ticket_api_model.dart';
import 'package:fwz/data/models/ticket/ticket_switch_model.dart';
import 'package:fwz/data/models/ticket/ticket_transfer_model.dart';
import 'package:fwz/data/models/ticket/user_ticket_model.dart';

class UserTicketRepository {
  UserTicketRepository._();
  static final UserTicketRepository instance = UserTicketRepository._();

  final Dio _dio = DioClient.dio;

  // Cached per account (CachePolicies.myTickets: shown instantly, always
  // refreshed). Purchases / gifts / switches invalidate it.
  static const _myTickets = CachedResource<List<UserTicketModel>>(
    policy: CachePolicies.myTickets,
    parse: _parseMyTickets,
  );

  static List<UserTicketModel> _parseMyTickets(Map<String, dynamic> body) {
    final list = body['data'] as List<dynamic>?;
    if (list == null) return [];
    return list
        .map((e) => UserTicketModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Map<String, dynamic> _eventQuery(String? eventId) => {
    'eventId': ?eventId,
  };

  /// GET /user-tickets/me?eventId=X — one event's owned tickets; every
  /// event's when [eventId] is null.
  Future<List<UserTicketModel>> getMyTickets({
    String? eventId,
    bool force = false,
  }) => _myTickets.fetch(
    ApiEndpoints.userTicketsMe,
    query: _eventQuery(eventId),
    force: force,
  );

  /// The saved copy for the signed-in account, or null; never the network.
  Future<Cached<List<UserTicketModel>>?> peekMyTickets({String? eventId}) =>
      _myTickets.peek(ApiEndpoints.userTicketsMe, query: _eventQuery(eventId));

  /// [peekMyTickets] from memory only (no await).
  Cached<List<UserTicketModel>>? peekMyTicketsSync({String? eventId}) =>
      _myTickets.peekSync(ApiEndpoints.userTicketsMe, query: _eventQuery(eventId));

  /// GET /user-tickets/me/today?eventId=X — the user's ticket for the
  /// event's today; null when there is none (not an error).
  Future<UserTicketModel?> getTodayTicket({String? eventId}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.userTicketMeToday,
        queryParameters: {'eventId': ?eventId},
      );
      final data = response.data?['data'] as Map<String, dynamic>?;
      if (data == null) return null;
      return UserTicketModel.fromJson(data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  /// GET /user-tickets/me/:id — one owned ticket's full detail (no price).
  Future<UserTicketModel> getUserTicketDetail(String userTicketId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.userTicketMeById(userTicketId),
    );
    final data = response.data!['data'] as Map<String, dynamic>;
    return UserTicketModel.fromJson(data);
  }

  /// POST /user-tickets/me/:id/features/:featureId/reveal — returns the
  /// CODE feature's code (`data.code`).
  Future<String> revealFeatureCode({
    required String userTicketId,
    required String featureId,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.userTicketFeatureReveal(userTicketId, featureId),
    );
    final data = response.data!['data'] as Map<String, dynamic>;
    return data['code'] as String? ?? '';
  }

  /// GET /tickets/:id — same shape as a GET /tickets?eventId=X item.
  Future<BrowseTicketModel> getTicketById(String ticketId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.ticketById(ticketId),
    );
    final data = response.data;
    final item = data!['data'] as Map<String, dynamic>;
    return BrowseTicketModel.fromJson(item);
  }

  /// POST /user-tickets/:id/transfer — [userTicketId] is the owned instance
  /// id; only the field matching [method] is sent.
  Future<TicketTransferResult> transferTicket({
    required String userTicketId,
    required TicketTransferMethod method,
    String? username,
    String? recipientQrCode,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.userTicketTransfer(userTicketId),
      data: {
        'method': method.apiValue,
        if (method == TicketTransferMethod.username) 'username': username,
        if (method == TicketTransferMethod.qr)
          'recipientQrCode': recipientQrCode,
      },
    );
    final data = response.data!['data'] as Map<String, dynamic>;
    return TicketTransferResult.fromJson(data);
  }

  /// POST /user-tickets/:id/transfer/recipient-preview — checks the recipient
  /// before transferring; the result is nested under `data.recipient`.
  Future<TicketTransferRecipient> previewRecipientTransfer({
    required String userTicketId,
    required TicketTransferMethod method,
    String? username,
    String? recipientQrCode,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.userTicketTransferRecipientPreview(userTicketId),
      data: {
        'method': method.apiValue,
        if (method == TicketTransferMethod.username) 'username': username,
        if (method == TicketTransferMethod.qr)
          'recipientQrCode': recipientQrCode,
      },
    );
    final data = response.data!['data'] as Map<String, dynamic>;
    final recipient = data['recipient'] as Map<String, dynamic>;
    return TicketTransferRecipient.fromJson(recipient);
  }

  /// POST /user-tickets/:id/switch/quote — safe to repeat; commits nothing.
  Future<TicketSwitchQuoteResponse> quoteSwitch({
    required String userTicketId,
    required String targetTicketId,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.userTicketSwitchQuote(userTicketId),
      data: {'targetTicketId': targetTicketId},
    );
    final data = response.data!['data'] as Map<String, dynamic>;
    return TicketSwitchQuoteResponse.fromJson(data);
  }

  /// POST /user-tickets/:id/switch — check `requiresPayment` before Paymob.
  /// [paymentMode] mirrors /checkout's; not yet verified on this endpoint.
  Future<TicketSwitchConfirmResponse> confirmSwitch({
    required String userTicketId,
    required String targetTicketId,
    String paymentMode = 'STANDARD',
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.userTicketSwitch(userTicketId),
      data: {
        'targetTicketId': targetTicketId,
        'clientType': 'MOBILE',
        'paymentMode': paymentMode,
      },
    );
    final data = response.data!['data'] as Map<String, dynamic>;
    return TicketSwitchConfirmResponse.fromJson(data);
  }

  /// GET /user-tickets/:id/switch/options — the source ticket and its
  /// server-filtered switch targets.
  Future<UserTicketSwitchOptionsResponse> getSwitchOptions(
    String userTicketId,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.userTicketSwitchOptions(userTicketId),
    );
    final data = response.data!['data'] as Map<String, dynamic>;
    return UserTicketSwitchOptionsResponse.fromJson(data);
  }
}
