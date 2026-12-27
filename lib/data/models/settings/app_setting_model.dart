/// One GET /settings row. [value] is a bool or an int depending on the
/// key; SettingsProvider casts it.
class AppSettingModel {
  final String key;
  final dynamic value;
  final String scope;
  final String? description;
  final DateTime? updatedAt;

  const AppSettingModel({
    required this.key,
    required this.value,
    required this.scope,
    this.description,
    this.updatedAt,
  });

  factory AppSettingModel.fromJson(Map<String, dynamic> json) {
    final rawUpdatedAt = json['updatedAt'] as String?;
    return AppSettingModel(
      key: json['key'] as String,
      value: json['value'],
      scope: json['scope'] as String? ?? 'GLOBAL',
      description: json['description'] as String?,
      updatedAt: rawUpdatedAt != null ? DateTime.tryParse(rawUpdatedAt) : null,
    );
  }
}
