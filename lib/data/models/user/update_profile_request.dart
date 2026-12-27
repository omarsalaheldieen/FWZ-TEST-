/// PATCH /me — all fields are optional.
/// Only non-null fields are included in the request body.
class UpdateProfileRequest {
  final String? displayName;
  final String? firstName;
  final String? lastName;
  final String? gender;
  final String? dateOfBirth;
  final String? avatar;
  final String? country;
  final String? city;
  final String? address;
  final String? language;

  const UpdateProfileRequest({
    this.displayName,
    this.firstName,
    this.lastName,
    this.gender,
    this.dateOfBirth,
    this.avatar,
    this.country,
    this.city,
    this.address,
    this.language,
  });

  /// Produces a map with only the non-null fields — safe for partial updates.
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (displayName != null) map['displayName'] = displayName;
    if (firstName != null) map['firstName'] = firstName;
    if (lastName != null) map['lastName'] = lastName;
    if (gender != null) map['gender'] = gender;
    if (dateOfBirth != null) map['dateOfBirth'] = dateOfBirth;
    if (avatar != null) map['avatar'] = avatar;
    if (country != null) map['country'] = country;
    if (city != null) map['city'] = city;
    if (address != null) map['address'] = address;
    if (language != null) map['language'] = language;
    return map;
  }
}
