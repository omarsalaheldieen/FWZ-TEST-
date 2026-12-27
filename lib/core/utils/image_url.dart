import 'package:fwz/core/config/app_config.dart';

final String _uploadsBase = '${AppConfig.base}/uploads/';

/// Resolves an API image field to a full URL (relative paths get the
/// uploads base). Returns null for null / empty values.
String? resolveImageUrl(dynamic value) {
  if (value == null) return null;
  final s = value.toString().trim();
  if (s.isEmpty) return null;
  if (s.startsWith('http://') || s.startsWith('https://')) return s;
  return '$_uploadsBase$s';
}
