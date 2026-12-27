class UserModel {
  final String id;
  final String username;
  final String email;
  final String? phone;
  final String? gender;
  final String? dateOfBirth;
  final String? qrCode;
  final String? firstName;
  final String? lastName;
  final String displayName;
  final String? avatar;
  final String? country;
  final String? city;
  final String? address;
  final bool isTwoFactorOn;
  final String otpChannel;
  final String status;
  final String language;
  final String? emailVerifiedAt;
  final String? phoneVerifiedAt;
  final String? createdAt;
  final String? updatedAt;

  /// Backend role names, e.g. ["ticket-scan"]. Empty for a normal user.
  final List<String> roles;

  /// Permission keys (e.g. "entry-scan:read") that drive client-side gating.
  final List<String> permissions;

  const UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.phone,
    this.gender,
    this.dateOfBirth,
    this.qrCode,
    this.firstName,
    this.lastName,
    required this.displayName,
    this.avatar,
    this.country,
    this.city,
    this.address,
    required this.isTwoFactorOn,
    required this.otpChannel,
    required this.status,
    required this.language,
    this.emailVerifiedAt,
    this.phoneVerifiedAt,
    this.createdAt,
    this.updatedAt,
    this.roles = const [],
    this.permissions = const [],
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      gender: json['gender'],
      dateOfBirth: json['dateOfBirth'],
      qrCode: json['qrCode'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      displayName: json['displayName'] ?? json['username'] ?? '',
      avatar: json['avatar'],
      country: json['country'],
      city: json['city'],
      address: json['address'],
      isTwoFactorOn: json['isTwoFactorOn'] ?? false,
      otpChannel: json['otpChannel'] ?? 'EMAIL',
      status: json['status'] ?? 'ACTIVE',
      language: json['language'] ?? 'en',
      emailVerifiedAt: json['emailVerifiedAt'],
      phoneVerifiedAt: json['phoneVerifiedAt'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      roles: (json['roles'] as List<dynamic>?)?.cast<String>() ?? const [],
      permissions:
          (json['permissions'] as List<dynamic>?)?.cast<String>() ?? const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'phone': phone,
      'gender': gender,
      'dateOfBirth': dateOfBirth,
      'qrCode': qrCode,
      'firstName': firstName,
      'lastName': lastName,
      'displayName': displayName,
      'avatar': avatar,
      'country': country,
      'city': city,
      'address': address,
      'isTwoFactorOn': isTwoFactorOn,
      'otpChannel': otpChannel,
      'status': status,
      'language': language,
      'emailVerifiedAt': emailVerifiedAt,
      'phoneVerifiedAt': phoneVerifiedAt,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'roles': roles,
      'permissions': permissions,
    };
  }

  // Sentinel: tells "not passed" apart from an explicit null in copyWith.
  static const _unset = Object();

  UserModel copyWith({
    String? id,
    String? username,
    String? email,
    Object? phone = _unset,
    Object? gender = _unset,
    Object? dateOfBirth = _unset,
    Object? qrCode = _unset,
    Object? firstName = _unset,
    Object? lastName = _unset,
    String? displayName,
    Object? avatar = _unset,
    Object? country = _unset,
    Object? city = _unset,
    Object? address = _unset,
    bool? isTwoFactorOn,
    String? otpChannel,
    String? status,
    String? language,
    Object? emailVerifiedAt = _unset,
    Object? phoneVerifiedAt = _unset,
    Object? createdAt = _unset,
    Object? updatedAt = _unset,
    List<String>? roles,
    List<String>? permissions,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      phone: phone == _unset ? this.phone : phone as String?,
      gender: gender == _unset ? this.gender : gender as String?,
      dateOfBirth: dateOfBirth == _unset
          ? this.dateOfBirth
          : dateOfBirth as String?,
      qrCode: qrCode == _unset ? this.qrCode : qrCode as String?,
      firstName: firstName == _unset ? this.firstName : firstName as String?,
      lastName: lastName == _unset ? this.lastName : lastName as String?,
      displayName: displayName ?? this.displayName,
      avatar: avatar == _unset ? this.avatar : avatar as String?,
      country: country == _unset ? this.country : country as String?,
      city: city == _unset ? this.city : city as String?,
      address: address == _unset ? this.address : address as String?,
      isTwoFactorOn: isTwoFactorOn ?? this.isTwoFactorOn,
      otpChannel: otpChannel ?? this.otpChannel,
      status: status ?? this.status,
      language: language ?? this.language,
      emailVerifiedAt: emailVerifiedAt == _unset
          ? this.emailVerifiedAt
          : emailVerifiedAt as String?,
      phoneVerifiedAt: phoneVerifiedAt == _unset
          ? this.phoneVerifiedAt
          : phoneVerifiedAt as String?,
      createdAt: createdAt == _unset ? this.createdAt : createdAt as String?,
      updatedAt: updatedAt == _unset ? this.updatedAt : updatedAt as String?,
      roles: roles ?? this.roles,
      permissions: permissions ?? this.permissions,
    );
  }
}

/// Client-side permission gating; UX only, the server is the real
/// authorization boundary.
extension UserPermissions on UserModel {
  bool hasPermission(String key) => permissions.contains(key);

  bool hasAnyPermission(Iterable<String> keys) =>
      keys.any(permissions.contains);

  bool hasAllPermissions(Iterable<String> keys) =>
      keys.every(permissions.contains);

  bool hasRole(String key) => roles.contains(key);

  /// True for any staff role (at least one permission).
  bool get isStaff => permissions.isNotEmpty;
}
