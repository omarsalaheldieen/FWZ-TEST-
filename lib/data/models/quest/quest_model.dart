/// A quest: AVAILABLE → COMPLETED (QR scan) → CLAIMED (claim credits
/// [score]). Non-QR quests are claimed directly from AVAILABLE.
class QuestModel {
  final String id;
  final String eventId;
  final String title;
  final String description;
  final int score;
  final QuestType type;
  final String? image;

  /// Card-sized art (quest_card.dart's 44x44 tile) — [image] is the
  /// larger detail-sheet version. Falls back to [image] when absent.
  final String? thumbnail;
  final bool isVisible;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String eventDayId;
  final QuestStatus status;

  /// Raw server value behind [status] (kept for unknown values).
  final String rawStatus;

  final DateTime? completedAt;
  final DateTime? claimedAt;

  /// Only present on the POST /quests/scan response — the scanned QR
  /// value echoed back. Never sent on the list endpoint.
  final String? qrCode;

  /// Scan response only: `ALREADY_COMPLETED_TODAY` for a re-scan of a quest
  /// completed earlier today (still HTTP 200); absent for a fresh scan.
  final String? result;

  /// The scan was a re-scan of a quest already completed today.
  bool get wasAlreadyCompletedToday =>
      result == QuestScanResultCode.alreadyCompletedToday;

  const QuestModel({
    required this.id,
    required this.eventId,
    required this.title,
    required this.description,
    required this.score,
    required this.type,
    this.image,
    this.thumbnail,
    required this.isVisible,
    this.createdAt,
    this.updatedAt,
    required this.eventDayId,
    required this.status,
    this.rawStatus = '',
    this.completedAt,
    this.claimedAt,
    this.qrCode,
    this.result,
  });

  bool get isQr => type == QuestType.qr;
  bool get isAvailable => status == QuestStatus.available;

  /// The "Claim {score}" button is live: COMPLETED, or an AVAILABLE non-QR
  /// quest.
  bool get isClaimable =>
      status == QuestStatus.completed ||
      (!isQr && status == QuestStatus.available);

  bool get isClaimed => status == QuestStatus.claimed;

  /// True only for an AVAILABLE QR quest — the sole state that shows the
  /// "Scan" CTA (POST /quests/scan) rather than a claim button.
  bool get needsScan => isQr && status == QuestStatus.available;

  factory QuestModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) =>
        v == null ? null : DateTime.tryParse(v as String);

    String localizedFallback(dynamic flat, dynamic localized) {
      if (flat is String && flat.isNotEmpty) return flat;
      if (localized is Map) {
        final en = localized['en'];
        if (en is String && en.isNotEmpty) return en;
        final ar = localized['ar'];
        if (ar is String && ar.isNotEmpty) return ar;
      }
      return flat is String ? flat : '';
    }

    String? imageValue(dynamic image, dynamic imageLocalized) {
      if (image is String && image.isNotEmpty) return image;
      if (imageLocalized is Map) {
        final en = imageLocalized['en'];
        if (en is String && en.isNotEmpty) return en;
        final ar = imageLocalized['ar'];
        if (ar is String && ar.isNotEmpty) return ar;
      }
      return null;
    }

    return QuestModel(
      id: json['id'] as String,
      eventId: json['eventId'] as String? ?? '',
      title: localizedFallback(json['title'], json['titleLocalized']),
      description: localizedFallback(
        json['description'],
        json['descriptionLocalized'],
      ),
      score: (json['score'] as num?)?.toInt() ?? 0,
      type: QuestType.fromString(json['type'] as String?),
      image: imageValue(json['image'], json['imageLocalized']),
      thumbnail: json['thumbnail'] as String?,
      isVisible: json['isVisible'] as bool? ?? true,
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
      eventDayId: json['eventDayId'] as String? ?? '',
      status: QuestStatus.fromString(json['status'] as String?),
      rawStatus: json['status'] as String? ?? '',
      completedAt: parseDate(json['completedAt']),
      claimedAt: parseDate(json['claimedAt']),
      qrCode: json['qrCode'] as String?,
      result: json['result'] as String?,
    );
  }
}

/// Quest type; non-QR quests skip the scan and claim directly.
enum QuestType {
  qr,
  unknown;

  static QuestType fromString(String? raw) {
    switch ((raw ?? '').toUpperCase()) {
      case 'QR':
        return QuestType.qr;
      default:
        return QuestType.unknown;
    }
  }
}

/// Quest status: AVAILABLE, COMPLETED, CLAIMED.
enum QuestStatus {
  available,
  completed,
  claimed,
  unknown;

  static QuestStatus fromString(String? raw) {
    switch ((raw ?? '').toUpperCase()) {
      case 'AVAILABLE':
        return QuestStatus.available;
      case 'COMPLETED':
        return QuestStatus.completed;
      case 'CLAIMED':
        return QuestStatus.claimed;
      default:
        return QuestStatus.unknown;
    }
  }
}

/// Known [QuestModel.result] values (raw strings; unknown = a fresh scan).
class QuestScanResultCode {
  QuestScanResultCode._();

  static const alreadyCompletedToday = 'ALREADY_COMPLETED_TODAY';
}
