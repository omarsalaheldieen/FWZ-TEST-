class RegisterValidateRequest {
  final String username;
  final String email;
  final String phone;

  RegisterValidateRequest({
    required this.username,
    required this.email,
    required this.phone,
  });

  Map<String, dynamic> toJson() => {
    'username': username,
    'email': email,
    'phone': phone,
  };
}
