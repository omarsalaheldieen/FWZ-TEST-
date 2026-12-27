import 'package:dio/dio.dart';
import 'package:fwz/core/cache/cached_resource.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/data/models/quest/quest_model.dart';

class QuestRepository {
  QuestRepository._();
  static final QuestRepository instance = QuestRepository._();

  final Dio _dio = DioClient.dio;

  // Cached per account (CachePolicies.quests: shown instantly, always
  // refreshed; statuses are per user). Scan / claim invalidate it.
  static const _quests = CachedResource<List<QuestModel>>(
    policy: CachePolicies.quests,
    parse: _parse,
  );

  static List<QuestModel> _parse(Map<String, dynamic> body) {
    final list = body['data'] as List<dynamic>;
    return list
        .map((e) => QuestModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Map<String, dynamic> _query(String? eventId) => {'eventId': ?eventId};

  /// GET /quests?eventId=X — public catalog; per-user status when signed
  /// in. Not paged: one page is expected to fit.
  Future<List<QuestModel>> getQuests({String? eventId, bool force = false}) =>
      _quests.fetch(ApiEndpoints.quests, query: _query(eventId), force: force);

  /// The saved copy, or null; never the network.
  Future<Cached<List<QuestModel>>?> peekQuests({String? eventId}) =>
      _quests.peek(ApiEndpoints.quests, query: _query(eventId));

  /// [peekQuests] from memory only (no await).
  Cached<List<QuestModel>>? peekQuestsSync({String? eventId}) =>
      _quests.peekSync(ApiEndpoints.quests, query: _query(eventId));

  /// POST /quests/:id/scan — [questId] goes in the path and the scanned
  /// [qrCode] in the body (both required). Returns the updated quest.
  Future<QuestModel> scanQuest(String questId, String qrCode) async {
    final response = await _dio.post(
      ApiEndpoints.questScanById(questId),
      data: {'qrCode': qrCode},
    );
    final data = response.data as Map<String, dynamic>;
    return QuestModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// POST /quests/:id/claim — finalizes a COMPLETED (non-QR: AVAILABLE) quest
  /// and credits its score. Returns the updated quest (CLAIMED).
  Future<QuestModel> claimQuest(String id) async {
    final response = await _dio.post(ApiEndpoints.questClaim(id));
    final data = response.data as Map<String, dynamic>;
    return QuestModel.fromJson(data['data'] as Map<String, dynamic>);
  }
}
