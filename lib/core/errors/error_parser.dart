import 'package:fwz/core/errors/app_error.dart';

class ErrorParser {
  static AppError parse(Map<String, dynamic> json) {
    final Map<String, dynamic>? error = json['error'] as Map<String, dynamic>?;

    final Map<String, dynamic>? details =
        error?['details'] as Map<String, dynamic>?;

    return AppError(
      code: error?['code'] as String? ?? 'UNKNOWN_ERROR',
      field: details?['field'] as String?,
      details: details,
      // Top-level `message` (the server never sends `error.message`).
      message: json['message'] as String?,
    );
  }
}
