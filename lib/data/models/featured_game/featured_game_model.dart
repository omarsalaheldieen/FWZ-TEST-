/// One game in an event's Featured Games band (`GET /featured-games`).
class FeaturedGameModel {
  final String id;
  final String? eventId;
  final String title;

  /// Logo URL; shown as uploaded.
  final String image;

  const FeaturedGameModel({
    required this.id,
    this.eventId,
    required this.title,
    required this.image,
  });

  factory FeaturedGameModel.fromJson(Map<String, dynamic> json) {
    return FeaturedGameModel(
      id: json['id']?.toString() ?? '',
      eventId: json['eventId'] as String?,
      title: (json['title'] as String? ?? '').trim(),
      image: (json['image'] as String? ?? '').trim(),
    );
  }
}
