import 'package:fwz/data/models/common/page_meta.dart';

/// One GET /users row (only the fields the Score Admin table uses).
class ScoreAdminUserListItemModel {
  final String id;
  final String username;
  final String? firstName;
  final String? lastName;

  const ScoreAdminUserListItemModel({
    required this.id,
    required this.username,
    this.firstName,
    this.lastName,
  });

  /// First + last name, or [username] when both are blank.
  String get fullName {
    final parts = [
      firstName,
      lastName,
    ].where((p) => p != null && p.trim().isNotEmpty).map((p) => p!.trim());
    final joined = parts.join(' ');
    return joined.isEmpty ? username : joined;
  }

  factory ScoreAdminUserListItemModel.fromJson(Map<String, dynamic> json) {
    return ScoreAdminUserListItemModel(
      id: json['id'] as String? ?? '',
      username: json['username'] as String? ?? '',
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
    );
  }
}

/// Full GET /users response — items + pagination meta, one parse step.
class ScoreAdminUsersPageModel {
  final List<ScoreAdminUserListItemModel> items;
  final PageMeta meta;

  const ScoreAdminUsersPageModel({required this.items, required this.meta});

  factory ScoreAdminUsersPageModel.fromJson(Map<String, dynamic> json) {
    final list = json['data'] as List<dynamic>? ?? [];
    return ScoreAdminUsersPageModel(
      items: list
          .map(
            (e) =>
                ScoreAdminUserListItemModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      meta: PageMeta.fromJson(
        json['meta'] as Map<String, dynamic>? ?? {},
        defaultLimit: 20,
      ),
    );
  }
}
