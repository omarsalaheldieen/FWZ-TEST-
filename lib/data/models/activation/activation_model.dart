import 'package:fwz/core/utils/hex_color.dart';
import 'package:fwz/core/utils/image_url.dart';
import 'package:fwz/data/models/event/event_model.dart' show SponsorModel;
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

// Booth theme
class ActivationBoothTheme {
  final String? accent;
  final String? primary;
  final String? secondary;

  const ActivationBoothTheme({this.accent, this.primary, this.secondary});

  factory ActivationBoothTheme.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ActivationBoothTheme();
    return ActivationBoothTheme(
      accent: json['accent'] as String?,
      primary: json['primary'] as String?,
      secondary: json['secondary'] as String?,
    );
  }

  Color? get primaryColor => parseHexColor(primary);
  Color? get accentColor => parseHexColor(accent);
  Color? get secondaryColor => parseHexColor(secondary);
}

// Booth
class ActivationBoothModel {
  final String id;
  final String name;
  final ActivationBoothTheme theme;
  final bool isActive;
  final List<SponsorModel> sponsors;

  const ActivationBoothModel({
    required this.id,
    required this.name,
    required this.theme,
    required this.isActive,
    this.sponsors = const [],
  });

  factory ActivationBoothModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const ActivationBoothModel(
        id: '',
        name: '',
        theme: ActivationBoothTheme(),
        isActive: false,
      );
    }
    return ActivationBoothModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      theme: ActivationBoothTheme.fromJson(
        json['theme'] as Map<String, dynamic>?,
      ),
      isActive: json['isActive'] as bool? ?? false,
      sponsors: (json['sponsors'] as List<dynamic>? ?? [])
          .map((e) => SponsorModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

// Ticket type reference
class ActivationTicketTypeRef {
  final String id;
  final String title;
  final String? iconColor;

  const ActivationTicketTypeRef({
    required this.id,
    required this.title,
    this.iconColor,
  });

  factory ActivationTicketTypeRef.fromJson(Map<String, dynamic> json) {
    return ActivationTicketTypeRef(
      id: json['id'] as String? ?? '',
      title: (json['title'] as String? ?? '').trim(),
      iconColor: json['iconColor'] as String?,
    );
  }
}

// Activation
class ActivationModel {
  final String id;
  final String eventId;
  final String boothId;
  final String name;
  final String? description;
  final String? thumbnail;
  final String? image;
  final String platform;
  final String category;

  /// Points per outcome (game config), not a per-user tally.
  final int winScore;
  final int loseScore;
  final int drawScore;
  final int? maxScorePerUser;
  final int waitingAreaCapacity;
  final int playingAreaCapacity;
  final int? cooldownSeconds;
  final bool isActive;
  final bool isVisible;
  final bool isDoubled;
  final bool isFeatured;

  /// Live number of people in the queue.
  final int queueCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final ActivationBoothModel booth;
  final List<ActivationTicketTypeRef> ticketTypes;

  /// Tiers excluded from this activation; the authoritative lock-check field.
  final List<ActivationTicketTypeRef> lockedTicketTypes;

  const ActivationModel({
    required this.id,
    required this.eventId,
    required this.boothId,
    required this.name,
    this.description,
    this.thumbnail,
    this.image,
    required this.platform,
    required this.category,
    required this.winScore,
    required this.loseScore,
    required this.drawScore,
    this.maxScorePerUser,
    required this.waitingAreaCapacity,
    required this.playingAreaCapacity,
    this.cooldownSeconds,
    required this.isActive,
    required this.isVisible,
    required this.isDoubled,
    required this.isFeatured,
    this.queueCount = 0,
    this.createdAt,
    this.updatedAt,
    required this.booth,
    this.ticketTypes = const [],
    this.lockedTicketTypes = const [],
  });

  /// Cover art — full image first (card art), thumbnail as fallback.
  String? get displayImage => image ?? thumbnail;

  /// First ticket tier that unlocks this activation, if any.
  ActivationTicketTypeRef? get primaryTicketType =>
      ticketTypes.isEmpty ? null : ticketTypes.first;

  factory ActivationModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) =>
        v == null ? null : DateTime.tryParse(v as String);

    return ActivationModel(
      id: json['id'] as String,
      eventId: json['eventId'] as String? ?? '',
      boothId: json['boothId'] as String? ?? '',
      name: (json['name'] as String? ?? '').trim(),
      description: json['description'] as String?,
      thumbnail: resolveImageUrl(json['thumbnail']),
      image: resolveImageUrl(json['image']),
      platform: json['platform'] as String? ?? '',
      category: json['category'] as String? ?? '',
      winScore: (json['winScore'] as num?)?.toInt() ?? 0,
      loseScore: (json['loseScore'] as num?)?.toInt() ?? 0,
      drawScore: (json['drawScore'] as num?)?.toInt() ?? 0,
      maxScorePerUser: (json['maxScorePerUser'] as num?)?.toInt(),
      waitingAreaCapacity: (json['waitingAreaCapacity'] as num?)?.toInt() ?? 0,
      playingAreaCapacity: (json['playingAreaCapacity'] as num?)?.toInt() ?? 0,
      cooldownSeconds: (json['cooldownSeconds'] as num?)?.toInt(),
      isActive: json['isActive'] as bool? ?? false,
      isVisible: json['isVisible'] as bool? ?? true,
      isDoubled: json['isDoubled'] as bool? ?? false,
      isFeatured: json['isFeatured'] as bool? ?? false,
      queueCount: (json['queueCount'] as num?)?.toInt() ?? 0,
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
      booth: ActivationBoothModel.fromJson(
        json['booth'] as Map<String, dynamic>?,
      ),
      ticketTypes: (json['ticketTypes'] as List<dynamic>? ?? [])
          .map(
            (e) => ActivationTicketTypeRef.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      lockedTicketTypes: (json['lockedTicketTypes'] as List<dynamic>? ?? [])
          .map(
            (e) => ActivationTicketTypeRef.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

/// Title-cased platform label (PLAYSTATION is shown as "PS").
extension ActivationPlatformLabel on String {
  String get activationPlatformLabel {
    if (isEmpty) return '';
    final lower = toLowerCase().replaceAll('_', ' ');
    if (lower == 'playstation') return 'PS';

    return lower
        .split(' ')
        .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  /// Icon per platform; consoles and unknown values use a controller icon.
  IconData get activationPlatformIcon {
    switch (toUpperCase()) {
      case 'PC':
        return PhosphorIconsFill.desktopTower;
      case 'WEB':
        return PhosphorIconsFill.globe;
      case 'MOBILE':
        return PhosphorIconsFill.deviceMobile;
      case 'PHYSICAL':
        return PhosphorIconsFill.mapPin;
      case 'PLAYSTATION':
      case 'XBOX':
      case 'ARCADE':
        return PhosphorIconsFill.gameController;
      default:
        return PhosphorIconsFill.gameController;
    }
  }
}
