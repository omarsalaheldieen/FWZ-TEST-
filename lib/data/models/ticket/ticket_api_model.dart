import 'package:fwz/core/utils/api_price.dart';
import 'package:fwz/core/utils/hex_color.dart';
import 'package:fwz/core/utils/image_url.dart';
import 'package:fwz/data/models/event/event_model.dart';
import 'package:fwz/data/models/ticket/ticket_feature_model.dart';
import 'package:material_ui/material_ui.dart';

// Ticket type
class TicketTypeModel {
  final String id;
  final String title;
  final String description;
  final String iconColor;
  final List<String> modules;

  /// `ticketType.features[]`: drives the detail sheet's features and the
  /// tier's "Included" pills ([modules] is the fallback).
  final List<TicketFeatureModel> features;

  const TicketTypeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.iconColor,
    required this.modules,
    this.features = const [],
  });

  factory TicketTypeModel.fromJson(Map<String, dynamic> json) =>
      TicketTypeModel(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        iconColor: json['iconColor'] as String? ?? kTierFallbackHex,
        modules: (json['modules'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList(),
        features: (json['features'] as List<dynamic>? ?? [])
            .map((e) => TicketFeatureModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  /// [iconColor] as a Color (grey fallback); use it for every tier icon.
  Color get color => parseHexColor(iconColor) ?? kTierFallbackColor;
}

// Event day (same shape on the list and detail endpoints)
class BrowseAgendaItem {
  final String time;
  final String activity;

  const BrowseAgendaItem({required this.time, required this.activity});

  factory BrowseAgendaItem.fromJson(Map<String, dynamic> json) =>
      BrowseAgendaItem(
        time: json['time'] as String? ?? '',
        activity: json['activity'] as String? ?? '',
      );
}

class BrowseEventDayModel {
  final String id;
  final String title;
  final String date;
  final String startTime;
  final String endTime;
  final String? description;
  final List<BrowseAgendaItem> agenda;

  const BrowseEventDayModel({
    required this.id,
    required this.title,
    required this.date,
    required this.startTime,
    required this.endTime,
    this.description,
    this.agenda = const [],
  });

  factory BrowseEventDayModel.fromJson(Map<String, dynamic> json) =>
      BrowseEventDayModel(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        date: json['date'] as String,
        startTime: json['startTime'] as String? ?? '',
        endTime: json['endTime'] as String? ?? '',
        description: json['description'] as String?,
        agenda: (json['agenda'] as List<dynamic>? ?? [])
            .map((e) => BrowseAgendaItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

// Active discount
class ActiveDiscountModel {
  final String bannerText;
  final int percentage;
  final String discountedPrice;

  const ActiveDiscountModel({
    required this.bannerText,
    required this.percentage,
    required this.discountedPrice,
  });

  factory ActiveDiscountModel.fromJson(Map<String, dynamic> json) {
    final rawPct = json['percentage'];
    final percentage = rawPct is num
        ? rawPct.toInt()
        : int.tryParse(rawPct?.toString() ?? '') ?? 0;
    return ActiveDiscountModel(
      bannerText: json['bannerText'] as String? ?? '',
      percentage: percentage,
      discountedPrice: apiPriceString(json['discountedPrice']),
    );
  }
}

// Browse ticket
class BrowseTicketModel {
  final String id;
  final String title;
  final String description;
  final String price;
  final int quantity;
  final int soldCount; // informational only
  final bool
  isSoldOut; // authoritative server flag — use this, not quantity == 0
  final bool isPurchasable;
  final String? coverImage; // always a full URL — resolved at parse time
  final String? logo; // always a full URL — resolved at parse time
  final String? scanStartTime;
  final String? scanEndTime;

  final TicketTypeModel? ticketType;
  final BrowseEventDayModel? eventDay;
  final ActiveDiscountModel? activeDiscount;
  final List<SponsorModel> sponsors;

  const BrowseTicketModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.quantity,
    this.soldCount = 0,
    this.isSoldOut = false,
    required this.isPurchasable,
    this.coverImage,
    this.logo,
    this.scanStartTime,
    this.scanEndTime,
    this.ticketType,
    this.eventDay,
    this.activeDiscount,
    required this.sponsors,
  });

  String get effectivePrice => activeDiscount?.discountedPrice ?? price;
  String? get originalPrice => activeDiscount != null ? price : null;
  double get effectivePriceValue => double.tryParse(effectivePrice) ?? 0;
  double? get originalPriceValue =>
      originalPrice != null ? double.tryParse(originalPrice!) : null;

  factory BrowseTicketModel.fromJson(Map<String, dynamic> json) {
    final ttJson = json['ticketType'] as Map<String, dynamic>?;
    final edJson = json['eventDay'] as Map<String, dynamic>?;
    final adJson = json['activeDiscount'] as Map<String, dynamic>?;

    return BrowseTicketModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      price: apiPriceString(json['price']),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      soldCount: (json['soldCount'] as num?)?.toInt() ?? 0,
      isSoldOut: json['isSoldOut'] as bool? ?? false,
      isPurchasable: json['isPurchasable'] as bool? ?? false,
      coverImage: resolveImageUrl(json['coverImage']),
      logo: resolveImageUrl(json['logo']),
      scanStartTime: json['scanStartTime'] as String?,
      scanEndTime: json['scanEndTime'] as String?,
      ticketType: ttJson != null ? TicketTypeModel.fromJson(ttJson) : null,
      eventDay: edJson != null ? BrowseEventDayModel.fromJson(edJson) : null,
      activeDiscount: adJson != null
          ? ActiveDiscountModel.fromJson(adJson)
          : null,
      sponsors: (json['sponsors'] as List<dynamic>? ?? [])
          .map((e) => SponsorModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
