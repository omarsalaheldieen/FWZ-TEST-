import 'package:fwz/data/models/ticket/ticket_feature_model.dart';

/// One ticket type's scan allowance for a feature (e.g. Gold: 5 scans).
class TicketFeatureTicketTypeModel {
  final String id;
  final String title;
  final int quantity;

  const TicketFeatureTicketTypeModel({
    required this.id,
    required this.title,
    required this.quantity,
  });

  factory TicketFeatureTicketTypeModel.fromJson(Map<String, dynamic> json) =>
      TicketFeatureTicketTypeModel(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      );
}

/// GET /ticket-features item (staff catalog with per-tier allowances).
class TicketFeatureDefinitionModel {
  final String id;
  final String eventId;
  final String name;
  final String? description;
  final TicketFeatureType type;

  /// CODE features only (e.g. "COMING_SOON").
  final String? codeAvailability;
  final bool isActive;
  final List<TicketFeatureTicketTypeModel> ticketTypes;

  const TicketFeatureDefinitionModel({
    required this.id,
    required this.eventId,
    required this.name,
    this.description,
    required this.type,
    this.codeAvailability,
    required this.isActive,
    this.ticketTypes = const [],
  });

  factory TicketFeatureDefinitionModel.fromJson(Map<String, dynamic> json) =>
      TicketFeatureDefinitionModel(
        id: json['id'] as String? ?? '',
        eventId: json['eventId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        description: json['description'] as String?,
        type: TicketFeatureType.fromString(json['type'] as String?),
        codeAvailability: json['codeAvailability'] as String?,
        isActive: json['isActive'] as bool? ?? true,
        ticketTypes: (json['ticketTypes'] as List<dynamic>? ?? [])
            .map(
              (e) => TicketFeatureTicketTypeModel.fromJson(
                e as Map<String, dynamic>,
              ),
            )
            .toList(),
      );
}
