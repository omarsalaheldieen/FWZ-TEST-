class ResetPasswordRequest {
  final String identifier;
  final String channel;

  ResetPasswordRequest({required this.identifier, required this.channel});

  Map<String, dynamic> toJson() {
    return {'identifier': identifier, 'channel': channel};
  }
}
