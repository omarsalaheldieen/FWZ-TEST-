import 'package:fwz/data/models/participation/participation_model.dart';

/// GET /activations/:id/participations — the waiting + playing roster.
class ActivationRosterModel {
  /// Players still in line (not called up yet).
  final int queuedCount;
  final int waitingAreaCount;
  final int playingCount;
  final List<ParticipationModel> items;

  const ActivationRosterModel({
    this.queuedCount = 0,
    required this.waitingAreaCount,
    required this.playingCount,
    required this.items,
  });

  factory ActivationRosterModel.fromJson(Map<String, dynamic> json) {
    final items = json['items'] as List<dynamic>? ?? const [];
    return ActivationRosterModel(
      queuedCount: (json['queuedCount'] as num?)?.toInt() ?? 0,
      waitingAreaCount: (json['waitingAreaCount'] as num?)?.toInt() ?? 0,
      playingCount: (json['playingCount'] as num?)?.toInt() ?? 0,
      items: items
          .map((e) => ParticipationModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
