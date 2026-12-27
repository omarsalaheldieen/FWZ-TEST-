import 'package:fwz/core/utils/image_url.dart';

/// Participation statuses, kept as strings so unknown values never crash.
class ParticipationStatus {
  ParticipationStatus._();

  // Active (room and live surface stay up)
  static const queued = 'QUEUED'; // in line, has a queue number
  static const waitingArea = 'WAITING_AREA'; // called up, waiting to play
  static const playing = 'PLAYING'; // currently playing
  // Terminal (the user is out of the queue)
  static const completed = 'COMPLETED'; // finished — see result WIN/LOSE/DRAW
  static const left = 'LEFT'; // user left voluntarily
  static const cancelled = 'CANCELLED';
  static const removed = 'REMOVED'; // removed by staff
  static const reported = 'REPORTED';
  static const flushed = 'FLUSHED'; // queue flushed/cleared

  /// Active = inside the queue/session (room and live surface stay up).
  /// An allow-list: unknown statuses count as inactive.
  static bool isActive(String status) =>
      status == queued || status == waitingArea || status == playing;

  /// Terminal = the participation is over and the user is out of the
  /// queue. Service/room/surface must tear down on ANY of these.
  static bool isTerminal(String status) =>
      status == completed ||
      status == left ||
      status == cancelled ||
      status == removed ||
      status == flushed ||
      status == reported;
}

/// Match result on a COMPLETED participation.
class ParticipationResult {
  ParticipationResult._();

  static const win = 'WIN';
  static const lose = 'LOSE';
  static const draw = 'DRAW';
}

/// The participant (only on the operate roster endpoint; null elsewhere).
class ParticipationUserModel {
  final String id;
  final String displayName;
  final String? firstName;
  final String? lastName;
  final String? avatar;

  const ParticipationUserModel({
    required this.id,
    required this.displayName,
    this.firstName,
    this.lastName,
    this.avatar,
  });

  factory ParticipationUserModel.fromJson(Map<String, dynamic> json) {
    return ParticipationUserModel(
      id: json['id'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      avatar: json['avatar'] as String?,
    );
  }
}

/// A user's queue entry for an activation.
class ParticipationModel {
  final String id;
  final String eventId;
  final String activationId;
  final String status;
  final String? result;
  final int? queueNumber;
  final DateTime? joinedAt;
  final DateTime? calledAt;
  final DateTime? playedAt;
  final DateTime? resolvedAt;
  final DateTime? cooldownEndsAt;

  /// Only present on GET /participations/me items (inline summary).
  final String? activationName;

  /// Activation image for the live surfaces (`image`, else `thumbnail`).
  final String? activationThumbnail;

  /// Only present on GET /activations/:id/participations items (the
  /// Activation Operate roster) — see ParticipationUserModel.
  final ParticipationUserModel? user;

  const ParticipationModel({
    required this.id,
    required this.eventId,
    required this.activationId,
    required this.status,
    this.result,
    this.queueNumber,
    this.joinedAt,
    this.calledAt,
    this.playedAt,
    this.resolvedAt,
    this.cooldownEndsAt,
    this.activationName,
    this.activationThumbnail,
    this.user,
  });

  bool get isActive => ParticipationStatus.isActive(status);

  factory ParticipationModel.fromJson(Map<String, dynamic> json) {
    final activation = json['activation'] as Map<String, dynamic>?;
    final user = json['user'] as Map<String, dynamic>?;
    return ParticipationModel(
      id: json['id'] as String,
      eventId: json['eventId'] as String? ?? '',
      activationId: json['activationId'] as String? ?? '',
      status: json['status'] as String? ?? '',
      result: json['result'] as String?,
      queueNumber: json['queueNumber'] as int?,
      joinedAt: _date(json['joinedAt']),
      calledAt: _date(json['calledAt']),
      playedAt: _date(json['playedAt']),
      resolvedAt: _date(json['resolvedAt']),
      cooldownEndsAt: _date(json['cooldownEndsAt']),
      activationName: activation?['name'] as String?,
      // Prefer the summary's `image` over `thumbnail`.
      activationThumbnail: resolveImageUrl(
        activation?['image'] ?? activation?['thumbnail'],
      ),
      user: user != null ? ParticipationUserModel.fromJson(user) : null,
    );
  }

  static DateTime? _date(dynamic v) =>
      v is String ? DateTime.tryParse(v) : null;

  /// Fills a missing activation name/image from a caller hint (the join
  /// response has no activation summary).
  ParticipationModel withActivationSummary({String? name, String? thumbnail}) {
    return ParticipationModel(
      id: id,
      eventId: eventId,
      activationId: activationId,
      status: status,
      result: result,
      queueNumber: queueNumber,
      joinedAt: joinedAt,
      calledAt: calledAt,
      playedAt: playedAt,
      resolvedAt: resolvedAt,
      cooldownEndsAt: cooldownEndsAt,
      activationName: activationName ?? name,
      activationThumbnail: activationThumbnail ?? thumbnail,
      user: user,
    );
  }

  /// Patches status/result from a `participation.updated` payload; REST
  /// stays the truth for everything else.
  ParticipationModel patchFromSocket(Map<String, dynamic> payload) {
    return ParticipationModel(
      id: id,
      eventId: eventId,
      activationId: activationId,
      status: payload['status'] as String? ?? status,
      result: payload['result'] as String? ?? result,
      queueNumber: queueNumber,
      joinedAt: joinedAt,
      calledAt: calledAt,
      playedAt: playedAt,
      resolvedAt: resolvedAt,
      cooldownEndsAt: cooldownEndsAt,
      activationName: activationName,
      activationThumbnail: activationThumbnail,
      user: user,
    );
  }

  /// Keeps [previous]'s activation name/image when it has them, so a
  /// refetch never downgrades a better image captured earlier.
  ParticipationModel preferExistingSummary(ParticipationModel? previous) {
    if (previous == null) return this;
    return ParticipationModel(
      id: id,
      eventId: eventId,
      activationId: activationId,
      status: status,
      result: result,
      queueNumber: queueNumber,
      joinedAt: joinedAt,
      calledAt: calledAt,
      playedAt: playedAt,
      resolvedAt: resolvedAt,
      cooldownEndsAt: cooldownEndsAt,
      activationName: previous.activationName ?? activationName,
      activationThumbnail: previous.activationThumbnail ?? activationThumbnail,
      user: user,
    );
  }

  /// Overrides activation name/image with the authoritative values from
  /// GET /activations when they're provided.
  ParticipationModel withAuthoritativeActivation({
    String? name,
    String? image,
  }) {
    return ParticipationModel(
      id: id,
      eventId: eventId,
      activationId: activationId,
      status: status,
      result: result,
      queueNumber: queueNumber,
      joinedAt: joinedAt,
      calledAt: calledAt,
      playedAt: playedAt,
      resolvedAt: resolvedAt,
      cooldownEndsAt: cooldownEndsAt,
      activationName: (name != null && name.isNotEmpty) ? name : activationName,
      activationThumbnail: (image != null && image.isNotEmpty)
          ? image
          : activationThumbnail,
      user: user,
    );
  }
}
