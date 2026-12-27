// Venue
class VenueModel {
  final String id;
  final String name;
  final String address;
  final String? mapLocation;
  final String? description;
  final List<String> facilities;
  final String? rules;
  final DateTime createdAt;
  final DateTime updatedAt;

  const VenueModel({
    required this.id,
    required this.name,
    required this.address,
    this.mapLocation,
    this.description,
    required this.facilities,
    this.rules,
    required this.createdAt,
    required this.updatedAt,
  });

  factory VenueModel.fromJson(Map<String, dynamic> json) => VenueModel(
    id: json['id'] as String,
    name: json['name'] as String,
    address: json['address'] as String? ?? '',
    mapLocation: json['mapLocation'] as String?,
    description: json['description'] as String?,
    facilities: (json['facilities'] as List<dynamic>? ?? [])
        .map((e) => e as String)
        .toList(),
    rules: json['rules'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );
}

/// Server-computed lifecycle phase of an event.
enum EventPhase {
  upcoming,
  ongoing,
  ended,
  unknown;

  static EventPhase fromJson(String? raw) {
    switch (raw?.toUpperCase()) {
      case 'UPCOMING':
        return EventPhase.upcoming;
      case 'ONGOING':
        return EventPhase.ongoing;
      case 'ENDED':
      case 'PAST':
      case 'COMPLETED':
        return EventPhase.ended;
      default:
        return EventPhase.unknown;
    }
  }
}

// Event (GET /events item and GET /events/:idOrSlug)
class EventModel {
  final String id;
  final String? slug;
  final String title;
  final String description;
  final String? rules;

  /// Logo for light backgrounds; null when the event has none.
  final String? logo;

  /// Logo for dark backgrounds; null when the event has none.
  final String? logoDark;
  final String? bannerImage;

  /// Publication status, e.g. PUBLISHED or ANNOUNCED.
  final String status;
  final String? defaultVenueId;
  final int dayCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// First and last calendar day (local midnight); null when unscheduled.
  final DateTime? startsOn;
  final DateTime? endsOn;
  final EventPhase phase;

  final VenueModel? defaultVenue;

  /// Days with their venue and sponsors embedded, sorted by date.
  final List<EventDayModel> days;

  /// Id of the event's theme (GET /themes/:id); null until it has one.
  final String? themeId;

  const EventModel({
    required this.id,
    this.slug,
    required this.title,
    required this.description,
    this.rules,
    this.logo,
    this.logoDark,
    this.bannerImage,
    required this.status,
    this.defaultVenueId,
    required this.dayCount,
    required this.createdAt,
    required this.updatedAt,
    this.startsOn,
    this.endsOn,
    this.phase = EventPhase.unknown,
    this.defaultVenue,
    this.days = const [],
    this.themeId,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    final venueJson = json['defaultVenue'] as Map<String, dynamic>?;
    final days =
        (json['days'] as List<dynamic>? ?? [])
            .map((e) => EventDayModel.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort(EventDayModel.compareByDate);

    return EventModel(
      id: json['id'] as String,
      slug: json['slug'] as String?,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      rules: json['rules'] as String?,
      logo: json['logo'] as String?,
      logoDark: json['logoDark'] as String?,
      bannerImage: json['bannerImage'] as String?,
      status: json['status'] as String? ?? '',
      defaultVenueId: json['defaultVenueId'] as String?,
      dayCount: (json['dayCount'] as num?)?.toInt() ?? days.length,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      startsOn: _parseDate(json['startsOn']),
      endsOn: _parseDate(json['endsOn']),
      phase: EventPhase.fromJson(json['phase'] as String?),
      defaultVenue: venueJson != null ? VenueModel.fromJson(venueJson) : null,
      days: days,
      themeId: json['themeId'] as String?,
    );
  }

  /// Logo for the given mode, falling back to the other mode's logo.
  String? logoFor({required bool isDark}) {
    final light = _nonBlank(logo);
    final dark = _nonBlank(logoDark);
    return isDark ? dark ?? light : light ?? dark;
  }

  static String? _nonBlank(String? url) {
    final trimmed = url?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  /// Path segment for GET /events/:idOrSlug and the event route.
  String get routeKey => (slug?.isNotEmpty ?? false) ? slug! : id;

  bool get isPublished => status.toUpperCase() == 'PUBLISHED';

  /// Teased only: shown as coming soon, no details, not openable.
  bool get isAnnounced => status.toUpperCase() == 'ANNOUNCED';
  bool get isOngoing => phase == EventPhase.ongoing;
  bool get isUpcoming => phase == EventPhase.upcoming;
  bool get isEnded => phase == EventPhase.ended;

  /// Tickets can be bought: published, scheduled and not over.
  bool get isBookable => isPublished && !isEnded && startsOn != null;

  bool get hasVenue => defaultVenue != null;

  /// Display venue name; "TBA" when no venue is set.
  String get venueName => defaultVenue?.name ?? 'TBA';
  String get venueAddress => defaultVenue?.address ?? '';
  String? get venueMapLink => defaultVenue?.mapLocation;

  /// Days that are both active and visible to attendees.
  List<EventDayModel> get publicDays =>
      days.where((d) => d.isActive && d.isVisible).toList();

  /// Sponsors of every public day, deduplicated by id in day order.
  List<SponsorModel> get sponsors {
    final byId = <String, SponsorModel>{};
    for (final day in publicDays) {
      for (final sponsor in day.sponsors) {
        byId.putIfAbsent(sponsor.id, () => sponsor);
      }
    }
    return byId.values.toList();
  }

  /// The public day whose date is [date] (local calendar day), if any.
  EventDayModel? dayOn(DateTime date) {
    for (final day in publicDays) {
      final d = day.dateTime;
      if (d != null &&
          d.year == date.year &&
          d.month == date.month &&
          d.day == date.day) {
        return day;
      }
    }
    return null;
  }

  /// Day to show for a live event on [now]: today's public day, else the
  /// next one, else the last. Null without public days.
  EventDayModel? currentOrNextDay(DateTime now) {
    final days = publicDays;
    if (days.isEmpty) return null;
    return nextDayFrom(now) ?? days.last;
  }

  /// The first public day on or after [now]'s calendar date; null when
  /// every public day is in the past (or there are none).
  EventDayModel? nextDayFrom(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    for (final day in publicDays) {
      final d = day.dateTime;
      if (d != null && !DateTime(d.year, d.month, d.day).isBefore(today)) {
        return day;
      }
    }
    return null;
  }

  /// Date [compareByNextDay] sorts on: the next public day (today or later),
  /// else [startsOn] when it is not in the past; null when neither.
  DateTime? nextDateFrom(DateTime now) {
    final next = nextDayFrom(now)?.dateTime;
    if (next != null) return next;
    final starts = startsOn;
    final today = DateTime(now.year, now.month, now.day);
    return starts != null && !starts.isBefore(today) ? starts : null;
  }

  /// Events-home order: the soonest next public day first, then a future
  /// [startsOn]; events with nothing ahead go last.
  static int compareByNextDay(EventModel a, EventModel b, DateTime now) {
    final ka = a.nextDateFrom(now);
    final kb = b.nextDateFrom(now);
    if (ka == null || kb == null) {
      if (ka == kb) return a.title.compareTo(b.title);
      return ka == null ? 1 : -1;
    }
    final byKey = ka.compareTo(kb);
    if (byKey != 0) return byKey;
    final sa = a.startsOn, sb = b.startsOn;
    if (sa != null && sb != null) {
      final byStart = sa.compareTo(sb);
      if (byStart != 0) return byStart;
    }
    return a.title.compareTo(b.title);
  }

  /// Local start of the first public day at or after [from]; falls back to
  /// [startsOn] at midnight. Null when nothing is scheduled.
  DateTime? nextStartAfter(DateTime from) {
    for (final day in publicDays) {
      final start = day.startDateTime;
      if (start != null && start.isAfter(from)) return start;
    }
    final starts = startsOn;
    if (starts != null && starts.isAfter(from)) return starts;
    return null;
  }

  static DateTime? _parseDate(Object? raw) {
    if (raw is! String || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }
}

// Event day
class EventDayModel {
  final String id;
  final String eventId;
  final String title;
  final String date;
  final String? description;
  final List<AgendaItem> agenda;
  final String startTime;
  final String endTime;
  final bool isActive;
  final bool isVisible;
  final int sortOrder;
  final int sponsorCount;
  final VenueModel? venue;
  final List<SponsorModel> sponsors;

  const EventDayModel({
    required this.id,
    required this.eventId,
    required this.title,
    required this.date,
    this.description,
    required this.agenda,
    required this.startTime,
    required this.endTime,
    required this.isActive,
    required this.isVisible,
    required this.sortOrder,
    required this.sponsorCount,
    this.venue,
    this.sponsors = const [],
  });

  factory EventDayModel.fromJson(Map<String, dynamic> json) {
    final venueJson = json['venue'] as Map<String, dynamic>?;
    return EventDayModel(
      id: json['id'] as String,
      eventId: json['eventId'] as String,
      title: json['title'] as String? ?? '',
      date: json['date'] as String,
      description: json['description'] as String?,
      agenda: (json['agenda'] as List<dynamic>? ?? [])
          .map((e) => AgendaItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      startTime: json['startTime'] as String? ?? '00:00:00',
      endTime: json['endTime'] as String? ?? '23:59:59',
      isActive: json['isActive'] as bool? ?? true,
      isVisible: json['isVisible'] as bool? ?? true,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      sponsorCount: (json['sponsorCount'] as num?)?.toInt() ?? 0,
      venue: venueJson != null ? VenueModel.fromJson(venueJson) : null,
      sponsors: (json['sponsors'] as List<dynamic>? ?? [])
          .map((e) => SponsorModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// [date] as a local calendar day.
  DateTime? get dateTime => DateTime.tryParse(date);

  /// [date] + [startTime] as a local timestamp.
  DateTime? get startDateTime => DateTime.tryParse('${date}T$startTime');

  /// Date order; [sortOrder] breaks ties within the same day.
  static int compareByDate(EventDayModel a, EventDayModel b) {
    final byDate = a.date.compareTo(b.date);
    return byDate != 0 ? byDate : a.sortOrder.compareTo(b.sortOrder);
  }
}

class AgendaItem {
  final String time;
  final String activity;

  const AgendaItem({required this.time, required this.activity});

  factory AgendaItem.fromJson(Map<String, dynamic> json) => AgendaItem(
    time: json['time'] as String? ?? '',
    activity: json['activity'] as String? ?? '',
  );
}

// Sponsor
class SponsorModel {
  final String id;
  final String name;
  final String? description;
  final String? link;

  /// Logo URLs — all 4 variants (may be null).
  final String? logoDark;
  final String? logoLight;
  final String? logoColoredDark;
  final String? logoColoredLight;

  const SponsorModel({
    required this.id,
    required this.name,
    this.description,
    this.link,
    this.logoDark,
    this.logoLight,
    this.logoColoredDark,
    this.logoColoredLight,
  });

  factory SponsorModel.fromJson(Map<String, dynamic> json) {
    final logos = json['logos'] as Map<String, dynamic>? ?? {};
    return SponsorModel(
      id: json['id'] as String,
      name: (json['name'] as String? ?? '').trim(),
      description: json['description'] as String?,
      link: json['link'] as String?,
      logoDark: logos['dark'] as String?,
      logoLight: logos['light'] as String?,
      logoColoredDark: logos['coloredDark'] as String?,
      logoColoredLight: logos['coloredLight'] as String?,
    );
  }

  /// Logo URL for the current brightness: colored first, then monochrome.
  String? logoUrl(bool isDark) {
    if (isDark) {
      return logoColoredDark ?? logoDark ?? logoColoredLight ?? logoLight;
    } else {
      return logoColoredLight ?? logoLight ?? logoColoredDark ?? logoDark;
    }
  }
}
