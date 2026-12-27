import 'package:dio/dio.dart';
import 'package:fwz/core/cache/cached_resource.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/data/models/activation/activation_model.dart';

class ActivationRepository {
  ActivationRepository._();
  static final ActivationRepository instance = ActivationRepository._();

  final Dio _dio = DioClient.dio;

  // Cached (CachePolicies.activations: 2 min without a request — the cards
  // show queueCount).
  static const _activations = CachedResource<List<ActivationModel>>(
    policy: CachePolicies.activations,
    parse: _parse,
  );

  static List<ActivationModel> _parse(Map<String, dynamic> body) {
    final list = body['data'] as List<dynamic>;
    return list
        .map((e) => ActivationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Map<String, dynamic> _query(String? eventId) => {
    'include': 'ticketTypes',
    'eventId': ?eventId,
  };

  /// GET /activations?eventId=X&include=ticketTypes: public catalog,
  /// cached inside its fresh window unless [force].
  Future<List<ActivationModel>> getActivations({
    String? eventId,
    bool force = false,
  }) => _activations.fetch(
    ApiEndpoints.activations,
    query: _query(eventId),
    force: force,
  );

  /// The saved copy, or null; never the network.
  Future<Cached<List<ActivationModel>>?> peekActivations({String? eventId}) =>
      _activations.peek(ApiEndpoints.activations, query: _query(eventId));

  /// [peekActivations] from memory only (no await).
  Cached<List<ActivationModel>>? peekActivationsSync({String? eventId}) =>
      _activations.peekSync(ApiEndpoints.activations, query: _query(eventId));

  /// GET /activations/:id — one activation, with ticketTypes.
  Future<ActivationModel> getActivationById(String id) async {
    final response = await _dio.get(ApiEndpoints.activationById(id));
    final data = response.data as Map<String, dynamic>;
    return ActivationModel.fromJson(data['data'] as Map<String, dynamic>);
  }
}
