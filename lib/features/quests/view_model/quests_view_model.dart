import 'package:fwz/core/app/providers/quests_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/data/models/quest/quest_model.dart';
import 'package:material_ui/material_ui.dart';

/// Quests page orchestration: provider passthrough, the two tab lists
/// and reload.
class QuestsViewModel extends ChangeNotifier {
  final QuestsProvider _provider;

  QuestsViewModel({QuestsProvider? provider})
    : _provider = provider ?? QuestsProvider.instance {
    _provider.addListener(_onProviderChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Skips a fetch AppBootstrap already ran
      _provider.load();
      UserTicketsProvider.instance.load();
    });
  }

  void _onProviderChanged() => notifyListeners();

  @override
  void dispose() {
    _provider.removeListener(_onProviderChanged);
    super.dispose();
  }

  // Provider passthrough
  /// First load only; also true before the first request, so the page
  /// shows its shimmer instead of the empty state.
  bool get isLoading =>
      !_provider.hasData && (_provider.isLoading || !_provider.hasError);
  bool get hasError => _provider.hasError;
  String? get errorMessage => _provider.errorMessage;

  Future<void> reload() => _provider.refresh();

  // Lists
  /// "All Quests" tab: unclaimed quests in server order.
  List<QuestModel> get all => _provider.quests;

  /// "Finished Quests" tab: CLAIMED quests from the same fetch.
  List<QuestModel> get finished => _provider.finishedQuests;

  // Actions
  /// Unused: QuestScanPage calls QuestsProvider.scan directly.
  Future<QuestModel> scan(String questId, String qrCode) =>
      _provider.scan(questId, qrCode);

  /// Unused: the card and sheet call QuestsProvider.claim directly.
  Future<QuestModel> claim(String id) => _provider.claim(id);
}
