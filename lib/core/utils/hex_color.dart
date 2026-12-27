import 'dart:ui';

/// Tier icon colour when the API sends none or a malformed one.
const kTierFallbackHex = '#898495';

/// [kTierFallbackHex] as a Color.
const kTierFallbackColor = Color(0xFF898495);

/// Parses `#RRGGBB` or `#AARRGGBB` (`#` optional); null when malformed.
Color? parseHexColor(String? hex) {
  if (hex == null) return null;
  var value = hex.trim();
  if (value.startsWith('#')) value = value.substring(1);
  if (value.length == 6) value = 'FF$value';
  if (value.length != 8) return null;
  final parsed = int.tryParse(value, radix: 16);
  return parsed == null ? null : Color(parsed);
}

/// Parses a theme colour, CSS order: `#RRGGBB` or `#RRGGBBAA` (alpha
/// last, as GET /themes/:id and Figma send it); null when malformed.
Color? parseCssHexColor(String? hex) {
  if (hex == null) return null;
  var value = hex.trim();
  if (value.startsWith('#')) value = value.substring(1);
  if (value.length == 6) value = '${value}FF';
  if (value.length != 8) return null;
  final parsed = int.tryParse(value, radix: 16);
  if (parsed == null) return null;
  // RRGGBBAA → AARRGGBB
  return Color(((parsed & 0xFF) << 24) | (parsed >> 8));
}
