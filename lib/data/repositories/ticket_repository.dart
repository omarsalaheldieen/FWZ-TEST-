import 'package:fwz/core/cache/cached_resource.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/data/models/ticket/ticket_api_model.dart';

class TicketRepository {
  TicketRepository._();
  static final TicketRepository instance = TicketRepository._();

  // Cached (CachePolicies.ticketCatalog: shown instantly, always refreshed —
  // stock and prices change; checkout re-checks on the server).
  static const _tickets = CachedResource<List<BrowseTicketModel>>(
    policy: CachePolicies.ticketCatalog,
    parse: _parse,
  );

  static List<BrowseTicketModel> _parse(Map<String, dynamic> body) {
    final list = body['data'] as List<dynamic>;
    return list
        .map((e) => BrowseTicketModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /tickets?eventId=X
  /// Returns all published tickets for the given event with all nested data.
  Future<List<BrowseTicketModel>> browseTickets(
    String eventId, {
    bool force = false,
  }) => _tickets.fetch(
    ApiEndpoints.tickets,
    query: {'eventId': eventId},
    force: force,
  );

  /// The saved catalog of [eventId], or null; never the network.
  Future<Cached<List<BrowseTicketModel>>?> peekTickets(String eventId) =>
      _tickets.peek(ApiEndpoints.tickets, query: {'eventId': eventId});

  /// [peekTickets] from memory only (no await).
  Cached<List<BrowseTicketModel>>? peekTicketsSync(String eventId) =>
      _tickets.peekSync(ApiEndpoints.tickets, query: {'eventId': eventId});
}
