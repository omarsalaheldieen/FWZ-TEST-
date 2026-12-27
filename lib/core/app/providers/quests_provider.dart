import 'dart:async';

import 'package:fwz/core/app/event_scope.dart';
import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/mixins/event_catalog_load.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/app_review/app_review_service.dart';
import 'package:fwz/core/utils/app_l10n.dart';
import 'package:fwz/data/models/quest/quest_model.dart';
import 'package:fwz/data/repositories/quest_repository.dart';
import 'package:material_ui/material_ui.dart';

class QuestsProvider extends ChangeNotifier
    with EventCatalogLoad<List<QuestModel>> {
  QuestsProvider._();
  static final QuestsProvider instance = QuestsProvider._();

  // Data
  final List<QuestModel> _quests = [];

  /// Everything the endpoint returned (diagnostics); UI uses [quests].
  List<QuestModel> get allQuests => List.unmodifiable(_quests);

  /// Visible, not-yet-claimed quests (the "All Quests" tab).
  List<QuestModel> get quests =>
      List.unmodifiable(_quests.where((q) => q.isVisible && !q.isClaimed));

  /// Visible, claimed quests (the "Finished Quests" tab).
  List<QuestModel> get finishedQuests =>
      List.unmodifiable(_quests.where((q) => q.isVisible && q.isClaimed));

  final QuestRepository _repo = QuestRepository.instance;

  /// [quest]'s event changed on the server: drop that event's saved list
  /// only (other events keep theirs).
  void _dropSaved(QuestModel quest) => unawaited(
    ApiCache.instance.invalidatePath(
      ApiEndpoints.quests,
      eventId: EventScope.eventOr(quest.eventId),
    ),
  );

  // Scan and claim
  /// POST /quests/:id/scan with the scanned [qrCode]; rethrows.
  Future<QuestModel> scan(String questId, String qrCode) async {
    final updated = await _repo.scanQuest(questId, qrCode);
    _upsert(updated);
    _dropSaved(updated);
    unawaited(AnalyticsService.logQuestScanSuccess(questId: questId));
    return updated;
  }

  /// POST /quests/:id/claim; rethrows.
  Future<QuestModel> claim(String id) async {
    final updated = await _repo.claimQuest(id);
    _upsert(updated);
    _dropSaved(updated);
    unawaited(
      AnalyticsService.logQuestClaimed(questId: id, score: updated.score),
    );
    unawaited(AppReviewService.maybeRequestReview());
    return updated;
  }

  /// Applies the quest returned by scan/claim.
  void _upsert(QuestModel updated) {
    final index = _quests.indexWhere((q) => q.id == updated.id);
    if (index >= 0) {
      _quests[index] = updated;
    } else {
      _quests.add(updated);
    }
    notifyListeners();
  }

  // Catalog load
  @override
  String get catalogTag => '[QuestsProvider]';

  @override
  String get catalogErrorMessage => appL10n().questsLoadError;

  @override
  Future<Cached<List<QuestModel>>?> peekCatalog(String eventId) =>
      _repo.peekQuests(eventId: eventId);

  @override
  Cached<List<QuestModel>>? peekCatalogSync(String eventId) =>
      _repo.peekQuestsSync(eventId: eventId);

  @override
  Future<List<QuestModel>> fetchCatalog(
    String eventId, {
    required bool force,
  }) => _repo.getQuests(eventId: eventId, force: force);

  @override
  void applyCatalog(List<QuestModel> data) => _quests
    ..clear()
    ..addAll(data);

  @override
  void clearCatalog() => _quests.clear();
}
