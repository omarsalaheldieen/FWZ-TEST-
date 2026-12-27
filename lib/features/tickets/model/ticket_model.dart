import 'package:fwz/core/utils/amount_format.dart';
import 'package:fwz/core/utils/ticket_date_format.dart';
import 'package:fwz/data/models/event/event_model.dart';
import 'package:fwz/data/models/ticket/ticket_api_model.dart';

/// A single agenda item inside a ticket detail sheet.
class TicketAgendaItem {
  final String time;
  final String title;

  const TicketAgendaItem({required this.time, required this.title});
}

/// A single purchasable ticket (one day / one event).
class TicketCard {
  final String id;
  final String eventName;
  final String description;
  final String
  date; // formatted date + start time e.g. "Jan 15, 2026 · 09:00 AM"
  final String startDate; // short date shown in sheet e.g. "Jan 15, 2026"
  final String price; // raw price string e.g. "299" or "299.00"
  final String? originalPrice; // null → no discount shown
  final bool isEarlyBird;
  final int? discountPercent;
  final String? discountBannerText;
  final String? coverImageUrl;

  /// Logo image (BrowseTicketModel.logo), read only by TicketCardWidget;
  /// other surfaces use [coverImageUrl]. Null shows the ticket placeholder.
  final String? logoUrl;
  final bool isVisible;
  final bool isSoldOut;
  final bool isPurchasable;
  final String tierTypeId;

  /// Raw event-day id, for same-day matching against owned tickets; empty
  /// without an event day.
  final String eventDayId;
  final List<TicketAgendaItem> agenda;
  final List<TicketSponsor> sponsors;
  final String? venueName;
  final String? venueMapLink;
  final String? venueDescription;
  final String? venueRules;
  final List<String> venueFacilities;

  const TicketCard({
    required this.id,
    required this.eventName,
    required this.description,
    required this.date,
    required this.startDate,
    required this.price,
    this.originalPrice,
    this.isEarlyBird = false,
    this.discountPercent,
    this.discountBannerText,
    this.coverImageUrl,
    this.logoUrl,
    this.isVisible = true,
    this.isSoldOut = false,
    this.isPurchasable = true,
    required this.tierTypeId,
    this.eventDayId = '',
    this.agenda = const [],
    this.sponsors = const [],
    this.venueName,
    this.venueMapLink,
    this.venueDescription,
    this.venueRules,
    this.venueFacilities = const [],
  });

  /// Card for a browse [ticket]. [agenda] and [venue] come from wherever
  /// the caller has the full day (event cache or the ticket detail).
  factory TicketCard.fromBrowse(
    BrowseTicketModel ticket, {
    List<TicketAgendaItem> agenda = const [],
    VenueModel? venue,
  }) {
    final discount = ticket.activeDiscount;
    return TicketCard(
      id: ticket.id,
      eventName: ticket.title,
      description: ticket.description,
      date: formatEventCardDate(
        ticket.eventDay?.date,
        ticket.eventDay?.startTime,
        ticket.eventDay?.endTime,
      ),
      startDate: formatEventDateShort(ticket.eventDay?.date),
      price: ticket.effectivePrice,
      originalPrice: ticket.originalPrice,
      isEarlyBird: discount != null,
      discountPercent: discount?.percentage,
      discountBannerText: discount?.bannerText,
      coverImageUrl: ticket.coverImage,
      logoUrl: ticket.logo,
      isSoldOut: ticket.isSoldOut,
      isPurchasable: ticket.isPurchasable,
      tierTypeId: ticket.ticketType?.id ?? '',
      eventDayId: ticket.eventDay?.id ?? '',
      agenda: agenda,
      sponsors: ticket.sponsors
          .map(
            (s) => TicketSponsor(
              id: s.id,
              name: s.name,
              logoDark: s.logoDark,
              logoLight: s.logoLight,
              logoColoredDark: s.logoColoredDark,
              logoColoredLight: s.logoColoredLight,
            ),
          )
          .toList(),
      venueName: venue?.name,
      venueMapLink: venue?.mapLocation,
      venueDescription: venue?.description,
      venueRules: venue?.rules,
      venueFacilities: venue?.facilities ?? const [],
    );
  }

  /// Numeric price — only use for arithmetic / analytics.
  double get priceValue => double.tryParse(price) ?? 0;

  /// Numeric original price — only use for arithmetic / analytics.
  double? get originalPriceValue =>
      originalPrice != null ? double.tryParse(originalPrice!) : null;

  /// Price is exactly 0: callers show `l10n.priceFree` instead of "EGP 0".
  bool get isFree => priceValue == 0;

  /// Same as [isFree] but for [originalPriceValue] — the crossed-out
  /// "was" price shown next to a discount.
  bool get isOriginalPriceFree => originalPriceValue == 0;

  /// Display-ready integer string e.g. "299" — strips trailing ".00".
  String get displayPrice {
    final d = double.tryParse(price);
    if (d == null) return price;
    return formatAmount(d);
  }

  String? get displayOriginalPrice {
    if (originalPrice == null) return null;
    final d = double.tryParse(originalPrice!);
    if (d == null) return originalPrice;
    return formatAmount(d);
  }
}

/// Minimal sponsor data carried inside a TicketCard.
class _TicketSponsor {
  final String id;
  final String name;
  final String? logoDark;
  final String? logoLight;
  final String? logoColoredDark;
  final String? logoColoredLight;

  const _TicketSponsor({
    required this.id,
    required this.name,
    required this.logoDark,
    required this.logoLight,
    required this.logoColoredDark,
    required this.logoColoredLight,
  });

  String? logoUrl(bool isDark) {
    if (isDark) {
      return logoColoredDark ?? logoDark ?? logoColoredLight ?? logoLight;
    } else {
      return logoColoredLight ?? logoLight ?? logoColoredDark ?? logoDark;
    }
  }
}

typedef TicketSponsor = _TicketSponsor;

/// A collapsible tier section (Gold Access, Platinum Access…).
class TicketTierSection {
  final String id;
  final String name;
  final String description;
  final String iconColor;

  /// "Included:" pill labels in the tier header: the ticket type's feature
  /// names (e.g. "Test Code"); empty when it has none.
  final List<String> perks;
  final List<TicketCard> cards;

  /// Event day description shown below the date in By Day mode.
  /// Null / empty → not rendered.
  final String? dayDescription;

  const TicketTierSection({
    required this.id,
    required this.name,
    required this.description,
    required this.iconColor,
    required this.perks,
    required this.cards,
    this.dayDescription,
  });
}

/// Top-level page model.
class TicketsModel {
  final String eventTitle;
  final String eventDescription;
  final String eventDates;
  final String? venue;
  final String? venueMapLink;

  /// Venue description text from the API (e.g. "Cairo Festival City Mall").
  final String? venueDescription;

  /// Venue rules text from the API (e.g. "CFC Rules").
  final String? venueRules;

  /// Facilities list from defaultVenue (e.g. ["RESTAURANT", "WIFI", ...]).
  final List<String> venueFacilities;

  /// Event-level rules from the API (e.g. "No outside food...").
  final String? eventRules;
  final String attendees;
  final List<TicketTierSection> tiers;

  const TicketsModel({
    required this.eventTitle,
    required this.eventDescription,
    required this.eventDates,
    this.venue,
    this.venueMapLink,
    this.venueDescription,
    this.venueRules,
    this.venueFacilities = const [],
    this.eventRules,
    required this.attendees,
    required this.tiers,
  });
}
