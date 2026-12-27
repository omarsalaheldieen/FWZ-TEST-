import 'package:dio/dio.dart';
import 'package:fwz/core/storage/app_storage.dart';

/// Sets Accept-Language from the saved locale (defaults to 'en').
class LocaleInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final languageCode = AppStorage.getLanguageCode() ?? 'en';
    options.headers['Accept-Language'] = languageCode;
    handler.next(options);
  }
}
