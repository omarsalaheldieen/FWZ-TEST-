enum ApiVersion { v1 }

extension ApiVersionExt on ApiVersion {
  String get value {
    switch (this) {
      case ApiVersion.v1:
        return '/v1';
    }
  }
}
