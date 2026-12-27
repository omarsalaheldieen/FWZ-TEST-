class ChangeEmailRequest {
  final String newEmail;
  const ChangeEmailRequest({required this.newEmail});
  Map<String, dynamic> toJson() => {'newEmail': newEmail};
}

class ChangePhoneRequest {
  final String newPhone;
  const ChangePhoneRequest({required this.newPhone});
  Map<String, dynamic> toJson() => {'newPhone': newPhone};
}

class ConfirmContactChangeRequest {
  final String code;
  const ConfirmContactChangeRequest({required this.code});
  Map<String, dynamic> toJson() => {'code': code};
}

class ReauthPasswordRequest {
  final String password;
  const ReauthPasswordRequest({required this.password});
  Map<String, dynamic> toJson() => {'password': password};
}
