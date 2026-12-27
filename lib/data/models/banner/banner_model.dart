enum BannerActionType {
  none,
  url,
  entity,
  screen;

  static BannerActionType fromApi(String? raw) {
    switch (raw) {
      case 'URL':
        return BannerActionType.url;
      case 'ENTITY':
        return BannerActionType.entity;
      case 'SCREEN':
        return BannerActionType.screen;
      case 'NONE':
      default:
        return BannerActionType.none;
    }
  }
}

/// Entity to open when the action is [BannerActionType.entity].
enum BannerEntityTarget {
  /// An event page (`targetId` = event id or slug).
  event,
  ticket,
  activation,
  raffle,
  prize;

  static BannerEntityTarget? fromApi(String? raw) {
    switch (raw) {
      case 'EVENT':
        return BannerEntityTarget.event;
      case 'TICKET':
        return BannerEntityTarget.ticket;
      case 'ACTIVATION':
        return BannerEntityTarget.activation;
      case 'RAFFLE':
        return BannerEntityTarget.raffle;
      case 'PRIZE':
        return BannerEntityTarget.prize;
      default:
        return null;
    }
  }
}

/// Screen to open when the action is [BannerActionType.screen].
enum BannerScreenTarget {
  tickets,
  activations,
  raffles,
  prizes,
  quests,
  leaderboard,
  myTickets;

  static BannerScreenTarget? fromApi(String? raw) {
    switch (raw) {
      case 'TICKETS':
        return BannerScreenTarget.tickets;
      case 'ACTIVATIONS':
        return BannerScreenTarget.activations;
      case 'RAFFLES':
        return BannerScreenTarget.raffles;
      case 'PRIZES':
        return BannerScreenTarget.prizes;
      case 'QUESTS':
        return BannerScreenTarget.quests;
      case 'LEADERBOARD':
        return BannerScreenTarget.leaderboard;
      case 'MY_TICKETS':
        return BannerScreenTarget.myTickets;
      default:
        return null;
    }
  }
}

/// GET /banners item: global (events home hero, `eventId` null) or of one
/// event (`GET /banners?eventId=`, event page carousel).
class BannerModel {
  final String id;

  /// The event the banner belongs to; null for a global banner.
  final String? eventId;
  final String image;

  /// Short kicker above the headline (e.g. "Connecta Play").
  final String? tag;
  final String? headline;
  final String? body;

  /// CTA text; the button shows only when set and the banner is actionable.
  final String? buttonLabel;

  /// Caption above the countdown (e.g. "Connecta Play Starts In").
  final String? countdownLabel;

  final BannerActionType actionType;

  /// Non-null only when [actionType] is [BannerActionType.url].
  final String? url;

  /// Non-null only when [actionType] is [BannerActionType.entity].
  final BannerEntityTarget? entityTarget;

  /// Non-null only when [actionType] is [BannerActionType.screen].
  final BannerScreenTarget? screenTarget;

  /// The entity's id, paired with [entityTarget].
  final String? targetId;

  /// Whether the card should show a live countdown to [endsAt].
  final bool showCountdown;
  final DateTime? endsAt;

  const BannerModel({
    required this.id,
    this.eventId,
    required this.image,
    this.tag,
    this.headline,
    this.body,
    this.buttonLabel,
    this.countdownLabel,
    required this.actionType,
    this.url,
    this.entityTarget,
    this.screenTarget,
    this.targetId,
    required this.showCountdown,
    this.endsAt,
  });

  /// True when the banner brings its own copy (rendered over the image);
  /// image-only banners carry their text in the artwork.
  bool get hasText =>
      _filled(tag) ||
      _filled(headline) ||
      _filled(body) ||
      _filled(buttonLabel);

  /// Shows the live countdown to [endsAt] (zeros once it has passed). The
  /// one rule both carousels use.
  bool get hasCountdown => showCountdown && endsAt != null;

  static bool _filled(String? v) => v != null && v.trim().isNotEmpty;

  /// False for none, or when the fields its action needs are missing.
  bool get isActionable {
    switch (actionType) {
      case BannerActionType.none:
        return false;
      case BannerActionType.url:
        return url != null && url!.isNotEmpty;
      case BannerActionType.entity:
        return entityTarget != null && targetId != null && targetId!.isNotEmpty;
      case BannerActionType.screen:
        return screenTarget != null;
    }
  }

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    final actionType = BannerActionType.fromApi(json['actionType'] as String?);
    final rawTargetType = json['targetType'] as String?;
    final rawEndsAt = json['endsAt'] as String?;

    return BannerModel(
      id: json['id'] as String,
      eventId: json['eventId'] as String?,
      image: json['image'] as String? ?? '',
      tag: _text(json['tag']),
      headline: _text(json['headline']),
      body: _text(json['body']),
      buttonLabel: _text(json['buttonLabel']),
      countdownLabel: _text(json['countdownLabel']),
      actionType: actionType,
      url: json['url'] as String?,
      entityTarget: actionType == BannerActionType.entity
          ? BannerEntityTarget.fromApi(rawTargetType)
          : null,
      screenTarget: actionType == BannerActionType.screen
          ? BannerScreenTarget.fromApi(rawTargetType)
          : null,
      targetId: json['targetId'] as String?,
      showCountdown: json['showCountdown'] as bool? ?? false,
      endsAt: rawEndsAt != null ? DateTime.tryParse(rawEndsAt) : null,
    );
  }

  /// Trimmed text, or null when missing or blank.
  static String? _text(Object? raw) {
    if (raw is! String) return null;
    final t = raw.trim();
    return t.isEmpty ? null : t;
  }
}
