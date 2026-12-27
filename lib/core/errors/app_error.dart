class AppError {
  final String code;
  final String? field;
  final Map<String, dynamic>? details;

  /// The server's top-level `message`; only used as AppErrorMapper.map()'s
  /// fallback for unmapped codes (not localized).
  final String? message;

  AppError({required this.code, this.field, this.details, this.message});
}
