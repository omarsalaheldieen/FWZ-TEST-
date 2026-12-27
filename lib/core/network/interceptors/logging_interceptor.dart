import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fwz/core/services/logger/log.dart';

class LoggingInterceptor extends Interceptor {
  static const _sensitiveHeaders = {'authorization', 'cookie'};

  static const _sensitiveBodyKeys = {
    'password',
    'code',
    'otp',
    'refreshToken',
    'accessToken',
  };

  Map<String, dynamic> _sanitizeHeaders(Map<String, dynamic> headers) {
    final sanitized = <String, dynamic>{};

    headers.forEach((key, value) {
      if (_sensitiveHeaders.contains(key.toLowerCase())) {
        sanitized[key] = '***REDACTED***';
      } else {
        sanitized[key] = value;
      }
    });

    return sanitized;
  }

  dynamic _sanitizeBody(dynamic data) {
    if (data is Map) {
      final sanitized = <String, dynamic>{};

      data.forEach((key, value) {
        if (_sensitiveBodyKeys.contains(key.toString())) {
          sanitized[key] = '***REDACTED***';
        } else {
          sanitized[key] = value;
        }
      });

      return sanitized;
    }

    return data;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    log.info('➡️ ${options.method} ${options.uri}');

    if (kDebugMode) {
      log.info('Headers: ${_sanitizeHeaders(options.headers)}');
      log.info('Body: ${_sanitizeBody(options.data)}');
    }

    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    log.info('✅ ${response.statusCode} ${response.requestOptions.uri}');

    if (kDebugMode) {
      log.info('Response: ${_sanitizeBody(response.data)}');
    }

    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    log.error('❌ ${err.response?.statusCode} ${err.requestOptions.uri}');

    if (kDebugMode) {
      log.error('Error: ${err.response?.data}');
    }

    super.onError(err, handler);
  }
}
