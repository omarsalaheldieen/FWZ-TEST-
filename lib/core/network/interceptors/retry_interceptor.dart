import 'dart:io';

import 'package:dio/dio.dart';

class RetryInterceptor extends Interceptor {
  final Dio dio;
  final int retries;
  final Duration delay;

  RetryInterceptor(
    this.dio, {
    this.retries = 1,
    this.delay = const Duration(milliseconds: 500),
  });

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Retry network errors only; HTTP errors pass through immediately.
    final isNetworkError =
        err.error is SocketException ||
        err.type == DioExceptionType.connectionError;

    if (!isNetworkError) {
      return handler.next(err);
    }

    int retryCount = err.requestOptions.extra['retry_count'] ?? 0;

    if (retryCount < retries) {
      err.requestOptions.extra['retry_count'] = retryCount + 1;
      await Future.delayed(delay);
      try {
        final response = await dio.fetch(err.requestOptions);
        return handler.resolve(response);
      } catch (e) {
        return handler.next(err);
      }
    }

    return handler.next(err);
  }
}
