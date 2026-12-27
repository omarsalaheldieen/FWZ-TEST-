/// GET /activations/assigned — an activation this staff account operates.
class AssignedActivationModel {
  final String id;
  final String name;
  final String? thumbnail;
  final String boothId;
  final int waitingAreaCapacity;
  final int playingAreaCapacity;

  const AssignedActivationModel({
    required this.id,
    required this.name,
    this.thumbnail,
    required this.boothId,
    this.waitingAreaCapacity = 0,
    this.playingAreaCapacity = 0,
  });

  factory AssignedActivationModel.fromJson(Map<String, dynamic> json) {
    return AssignedActivationModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      thumbnail: json['thumbnail'] as String?,
      boothId: json['boothId'] as String? ?? '',
      waitingAreaCapacity: json['waitingAreaCapacity'] as int? ?? 0,
      playingAreaCapacity: json['playingAreaCapacity'] as int? ?? 0,
    );
  }
}
