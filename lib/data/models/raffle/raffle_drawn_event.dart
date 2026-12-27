import 'package:fwz/core/utils/hex_color.dart';
import 'package:material_ui/material_ui.dart';

/// The `raffle.drawn` socket payload (display-only; drawn is not won).
class RaffleDrawnEvent {
  const RaffleDrawnEvent({
    required this.raffleId,
    required this.entryId,
    required this.title,
    required this.winScreenMessage,
    required this.hasFlicker,
    this.flickerColorPrimary,
    this.flickerColorSecondary,
  });

  final String raffleId;
  final String entryId;
  final String title;
  final String winScreenMessage;
  final bool hasFlicker;

  /// Null means the app's default flicker colors.
  final Color? flickerColorPrimary;
  final Color? flickerColorSecondary;

  factory RaffleDrawnEvent.fromSocket(Map<String, dynamic> json) {
    return RaffleDrawnEvent(
      raffleId: json['raffleId']?.toString() ?? '',
      entryId: json['entryId']?.toString() ?? '',
      title: (json['title'] as String?)?.trim() ?? '',
      winScreenMessage: (json['winScreenMessage'] as String?)?.trim() ?? '',
      hasFlicker: json['hasFlicker'] == true,
      flickerColorPrimary: _parseColor(json['flickerColorPrimary']),
      flickerColorSecondary: _parseColor(json['flickerColorSecondary']),
    );
  }

  /// Parses `#RRGGBB` / `#AARRGGBB` (`#` optional); null when invalid.
  static Color? _parseColor(dynamic value) =>
      value is String ? parseHexColor(value) : null;
}
