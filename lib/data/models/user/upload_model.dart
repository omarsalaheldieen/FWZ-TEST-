/// Response from POST /uploads
class UploadModel {
  final String id;
  final String key;
  final String url;
  final String purpose;
  final String originalName;
  final String mimeType;
  final int size;

  const UploadModel({
    required this.id,
    required this.key,
    required this.url,
    required this.purpose,
    required this.originalName,
    required this.mimeType,
    required this.size,
  });

  factory UploadModel.fromJson(Map<String, dynamic> json) {
    return UploadModel(
      id: json['id'] ?? '',
      key: json['key'] ?? '',
      url: json['url'] ?? '',
      purpose: json['purpose'] ?? '',
      originalName: json['originalName'] ?? '',
      mimeType: json['mimeType'] ?? '',
      size: json['size'] ?? 0,
    );
  }
}
