class VerifyResponseDto {
  final bool success;
  final String message;
  final VerifyResponseDataDto data;
  final String path;
  final DateTime timestamp;
  final String requestId;

  VerifyResponseDto({
    required this.success,
    required this.message,
    required this.data,
    required this.path,
    required this.timestamp,
    required this.requestId,
  });

  factory VerifyResponseDto.fromJson(Map<String, dynamic> json) {
    return VerifyResponseDto(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: VerifyResponseDataDto.fromJson(json['data']),
      path: json['path'] as String,
      timestamp: DateTime.parse(json['timestamp']),
      requestId: json['requestId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.toJson(),
      'path': path,
      'timestamp': timestamp.toIso8601String(),
      'requestId': requestId,
    };
  }
}

class VerifyResponseDataDto {
  final String transactionalToken;

  VerifyResponseDataDto({required this.transactionalToken});

  factory VerifyResponseDataDto.fromJson(Map<String, dynamic> json) {
    return VerifyResponseDataDto(
      transactionalToken: json['transactionalToken'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'transactionalToken': transactionalToken};
  }
}
