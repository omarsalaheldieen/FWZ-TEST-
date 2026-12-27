class SendOtpRequest {
  final String identifier;
  final String channel;

  SendOtpRequest({required this.identifier, required this.channel});

  Map<String, dynamic> toJson() => {
    'identifier': identifier,
    'channel': channel,
  };
}

class SendOtpResponse {
  final bool success;
  final String message;
  final OtpData data;

  SendOtpResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory SendOtpResponse.fromJson(Map<String, dynamic> json) {
    return SendOtpResponse(
      success: json['success'],
      message: json['message'],
      data: OtpData.fromJson(json['data']),
    );
  }
}

class OtpData {
  final String channel;
  final int expiresIn;
  final String target;
  final String transactionalToken;

  OtpData({
    required this.channel,
    required this.expiresIn,
    required this.target,
    required this.transactionalToken,
  });

  factory OtpData.fromJson(Map<String, dynamic> json) {
    return OtpData(
      channel: json['channel'],
      expiresIn: json['expiresIn'],
      target: json['target'],
      transactionalToken: json['transactionalToken'],
    );
  }
}
