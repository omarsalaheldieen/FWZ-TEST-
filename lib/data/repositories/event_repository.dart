import 'package:dio/dio.dart';
import 'package:fwz/core/cache/cached_resource.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/data/models/event/event_model.dart';

/// Events API. The event endpoints are public and embed each day's venue
/// and sponsors, so no per-day request is needed.
class EventRepository {
  EventRepository._();
  static final EventRepository instance = EventRepository._();

  final Dio _dio = DioClient.dio;

  static const _include = 'days,defaultVenue';

  static const _eventsQuery = <String, dynamic>{
    'page': 1,
    'limit': 100,
    'sortBy': 'createdAt',
    'sortOrder': 'asc',
    'include': _include,
  };
  static const _eventQuery = <String, dynamic>{'include': _include};

  // Cached (CachePolicies.events / eventDetail: 10 min without a request).
  static const _events = CachedResource<List<EventModel>>(
    policy: CachePolicies.events,
    parse: _parseEvents,
  );
  static const _event = CachedResource<EventModel>(
    policy: CachePolicies.eventDetail,
    parse: _parseEvent,
  );

  static List<EventModel> _parseEvents(Map<String, dynamic> body) {
    final list = body['data'] as List<dynamic>? ?? const [];
    return list
        .map((e) => EventModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static EventModel _parseEvent(Map<String, dynamic> body) =>
      EventModel.fromJson(body['data'] as Map<String, dynamic>);

  /// GET /events — every public event, oldest first. Served from the cache
  /// inside its fresh window unless [force].
  Future<List<EventModel>> getEvents({bool force = false}) =>
      _events.fetch(ApiEndpoints.events, query: _eventsQuery, force: force);

  /// The saved GET /events copy, or null; never the network.
  Future<Cached<List<EventModel>>?> peekEvents() =>
      _events.peek(ApiEndpoints.events, query: _eventsQuery);

  /// GET /events/:idOrSlug — one event with days, venue and sponsors.
  Future<EventModel> getEvent(String idOrSlug, {bool force = false}) =>
      _event.fetch(
        ApiEndpoints.eventByIdOrSlug(idOrSlug),
        query: _eventQuery,
        force: force,
      );

  /// The saved GET /events/:idOrSlug copy, or null; never the network.
  Future<Cached<EventModel>?> peekEvent(String idOrSlug) =>
      _event.peek(ApiEndpoints.eventByIdOrSlug(idOrSlug), query: _eventQuery);

  /// GET /event-days/today (?eventId= when signed in): the server's "today"
  /// for that event; null when no day is active.
  Future<EventDayModel?> getTodayEventDay({required String eventId}) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.eventDaysToday,
        queryParameters: {'eventId': eventId},
      );
      final data = response.data as Map<String, dynamic>?;
      final day = data?['data'] as Map<String, dynamic>?;
      if (day == null) return null;
      return EventDayModel.fromJson(day);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }
}

/// Picks the event the app treats as "current" when none was chosen:
/// the first ongoing one, else the next upcoming one, else the newest.
EventModel? pickFeaturedEvent(List<EventModel> events) {
  if (events.isEmpty) return null;
  for (final e in events) {
    if (e.isOngoing) return e;
  }
  final upcoming = events.where((e) => e.isUpcoming).toList()
    ..sort((a, b) {
      final sa = a.startsOn, sb = b.startsOn;
      if (sa == null && sb == null) return 0;
      if (sa == null) return 1;
      if (sb == null) return -1;
      return sa.compareTo(sb);
    });
  if (upcoming.isNotEmpty) return upcoming.first;
  return events.last;
}
