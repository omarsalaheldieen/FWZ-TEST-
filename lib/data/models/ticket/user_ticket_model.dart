import 'package:fwz/core/app/providers/event_day_provider.dart';
import 'package:fwz/core/utils/hex_color.dart';
import 'package:fwz/core/utils/image_url.dart';
import 'package:fwz/data/models/ticket/ticket_api_model.dart';
import 'package:fwz/data/models/ticket/ticket_feature_model.dart';
import 'package:material_ui/material_ui.dart';

enum UserTicketStatus {
  confirmed,
  used,
  refunded,
  expired,
  cancelled,
  transferredOut,
  switchedOut,
  unknown;

  static UserTicketStatus fromString(String raw) {
    switch (raw.toUpperCase()) {
      case 'CONFIRMED':
        return UserTicketStatus.confirmed;
      case 'USED':
        return UserTicketStatus.used;
      case 'REFUNDED':
        return UserTicketStatus.refunded;
      case 'EXPIRED':
        return UserTicketStatus.expired;
      case 'CANCELLED':
        return UserTicketStatus.cancelled;
      case 'TRANSFARRED_OUT':
      case 'TRANSFERRED_OUT':
        return UserTicketStatus.transferredOut;
      case 'SWITCHED_OUT':
        return UserTicketStatus.switchedOut;
      default:
        return UserTicketStatus.unknown;
    }
  }

  bool get isActive => this == confirmed || this == used;
  bool get isHistory =>
      this == refunded ||
      this == expired ||
      this == cancelled ||
      this == transferredOut ||
      this == switchedOut;
}

class UserTicketTypeModel {
  final String id;
  final String title;
  final String iconColor;
  final List<String> modules;

  const UserTicketTypeModel({
    required this.id,
    required this.title,
    required this.iconColor,
    this.modules = const [],
  });

  factory UserTicketTypeModel.fromJson(Map<String, dynamic> json) =>
      UserTicketTypeModel(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        iconColor: json['iconColor'] as String? ?? kTierFallbackHex,
        modules:
            (json['modules'] as List?)?.whereType<String>().toList() ??
            const [],
      );

  Color get color => parseHexColor(iconColor) ?? kTierFallbackColor;
}

class UserTicketEventDayModel {
  final String id;
  final String title;
  final String date;
  final String startTime;

  /// Optional; not every response that embeds an eventDay sends it.
  final String? endTime;

  /// GET /user-tickets/me/:id's `ticket.eventDay.agenda[]`.
  final List<BrowseAgendaItem> agenda;

  const UserTicketEventDayModel({
    required this.id,
    required this.title,
    required this.date,
    required this.startTime,
    this.endTime,
    this.agenda = const [],
  });

  factory UserTicketEventDayModel.fromJson(Map<String, dynamic> json) =>
      UserTicketEventDayModel(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        date: json['date'] as String? ?? '',
        startTime: json['startTime'] as String? ?? '',
        endTime: json['endTime'] as String?,
        agenda: (json['agenda'] as List<dynamic>? ?? [])
            .map((e) => BrowseAgendaItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class UserTicketInfoModel {
  final String id;
  final String title;
  final String? coverImage; // always a full URL — resolved at parse time

  /// The ticket's logo; null when the endpoint omits it.
  final String? logo;
  final UserTicketTypeModel ticketType;
  final UserTicketEventDayModel eventDay;

  const UserTicketInfoModel({
    required this.id,
    required this.title,
    this.coverImage,
    this.logo,
    required this.ticketType,
    required this.eventDay,
  });

  factory UserTicketInfoModel.fromJson(Map<String, dynamic> json) =>
      UserTicketInfoModel(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        coverImage: resolveImageUrl(json['coverImage']),
        logo: resolveImageUrl(json['logo']),
        ticketType: UserTicketTypeModel.fromJson(
          json['ticketType'] as Map<String, dynamic>? ?? {},
        ),
        eventDay: UserTicketEventDayModel.fromJson(
          json['eventDay'] as Map<String, dynamic>? ?? {},
        ),
      );
}

/// The small top-level `event` summary on GET /user-tickets/me/:id.
class UserTicketEventSummaryModel {
  final String id;
  final String title;
  final String? bannerImage;

  const UserTicketEventSummaryModel({
    required this.id,
    required this.title,
    this.bannerImage,
  });

  factory UserTicketEventSummaryModel.fromJson(Map<String, dynamic> json) =>
      UserTicketEventSummaryModel(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        bannerImage: resolveImageUrl(json['bannerImage']),
      );
}

/// An owned ticket instance (GET /user-tickets/me, GET /user-tickets/me/:id
/// and the switch response's source/new tickets).
class UserTicketModel {
  final String id;
  final UserTicketStatus status;
  final String source;
  final String? originalOrderItemId;
  final String? switchedFromUserTicketId;
  final String currentOwnerUserId;
  final String createdAt;
  final UserTicketInfoModel ticket;
  final UserTicketEventSummaryModel? event;
  final String? usedAt;
  final int scanCount;

  /// Per-instance feature usage; only sent by GET /user-tickets/me/:id.
  final List<UserTicketFeatureModel> features;

  /// Set only on GET /user-tickets/me/:id when switched from another ticket.
  final UserTicketModel? switchedFromUserTicket;

  /// Set only when this ticket was later switched into another (now stale).
  final UserTicketModel? switchedToUserTicket;

  const UserTicketModel({
    required this.id,
    required this.status,
    required this.source,
    this.originalOrderItemId,
    this.switchedFromUserTicketId,
    required this.currentOwnerUserId,
    required this.createdAt,
    required this.ticket,
    this.event,
    this.usedAt,
    this.scanCount = 0,
    this.features = const [],
    this.switchedFromUserTicket,
    this.switchedToUserTicket,
  });

  /// Acquired as a gift (drives the "Gift" badge); independent of [status].
  bool get isGifted => source.toUpperCase() == 'GIFTED';

  /// Issued by a switch/upgrade (drives the "Upgraded" badge); such a ticket
  /// can't be switched again. Not the same as [UserTicketStatus.switchedOut].
  bool get isSwitched => source.toUpperCase() == 'SWITCHED';

  /// When [ticket.eventDay] ends: date + endTime, or 23:59:59 without one.
  /// An endTime at or before startTime means the session ends the next day.
  DateTime? get _eventDayEndsAt {
    final date = ticket.eventDay.date;
    if (date.isEmpty) return null;
    final startTime = ticket.eventDay.startTime;
    final endTime = ticket.eventDay.endTime;
    if (endTime == null || endTime.isEmpty) {
      return DateTime.tryParse('$date 23:59:59');
    }
    var endsAt = DateTime.tryParse('$date $endTime');
    if (endsAt == null) return null;
    if (startTime.isNotEmpty && endTime.compareTo(startTime) <= 0) {
      endsAt = endsAt.add(const Duration(days: 1));
    }
    return endsAt;
  }

  /// The event date is before the server's today (false while unknown).
  /// Only affects `used` tickets; expiry always comes from the backend.
  bool get isDayOver {
    final todayDateString = EventDayProvider.instance.todayDateString;
    if (todayDateString == null) return false;
    final eventDate = ticket.eventDay.date;
    if (eventDate.isEmpty) return false;
    return eventDate.compareTo(todayDateString) < 0;
  }

  /// My Tickets Active tab: confirmed, or used but still same-day.
  bool get isActiveTab =>
      status.isActive && !(status == UserTicketStatus.used && isDayOver);

  /// My Tickets History tab: history statuses, plus used once the day is over.
  bool get isHistoryTab =>
      status.isHistory || (status == UserTicketStatus.used && isDayOver);

  factory UserTicketModel.fromJson(Map<String, dynamic> json) {
    UserTicketModel? tryParseNested(dynamic raw) {
      if (raw is! Map<String, dynamic>) return null;
      try {
        return UserTicketModel.fromJson(raw);
      } catch (_) {
        return null;
      }
    }

    return UserTicketModel(
      id: json['id'] as String? ?? '',
      status: UserTicketStatus.fromString(json['status'] as String? ?? ''),
      source: json['source'] as String? ?? '',
      originalOrderItemId: json['originalOrderItemId'] as String?,
      switchedFromUserTicketId: json['switchedFromUserTicketId'] as String?,
      currentOwnerUserId: json['currentOwnerUserId'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
      ticket: UserTicketInfoModel.fromJson(
        json['ticket'] as Map<String, dynamic>? ?? {},
      ),
      event: json['event'] is Map<String, dynamic>
          ? UserTicketEventSummaryModel.fromJson(
              json['event'] as Map<String, dynamic>,
            )
          : null,
      usedAt: json['usedAt'] as String?,
      scanCount: (json['scanCount'] as num?)?.toInt() ?? 0,
      features: (json['features'] as List<dynamic>? ?? [])
          .map(
            (e) => UserTicketFeatureModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      switchedFromUserTicket: tryParseNested(json['switchedFromUserTicket']),
      switchedToUserTicket: tryParseNested(json['switchedToUserTicket']),
    );
  }
}
