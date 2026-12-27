import 'package:dio/dio.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/error_parser.dart';
import 'package:fwz/features/server_down/view_model/server_down_view_model.dart';

class ErrorInterceptor extends Interceptor {
  /// When set, 500/502/503 responses show the server-down overlay.
  final ServerDownViewModel? serverDown;

  const ErrorInterceptor({this.serverDown});

  /// HTTP status codes that trigger the server-down overlay.
  static const _serverErrorCodes = {500, 502, 503};

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Already an AppError (e.g. from AuthInterceptor): pass it through.
    if (err.error is AppError) {
      return handler.next(err);
    }

    final statusCode = err.response?.statusCode;

    // Server down (500/502/503): show the overlay and still reject the call.
    if (statusCode != null && _serverErrorCodes.contains(statusCode)) {
      serverDown?.showServerDownOverlay(
        requestOptions: err.requestOptions,
        statusCode: statusCode,
      );

      // Reject with a specific code so ViewModels can ignore it if desired.
      handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          response: err.response,
          type: err.type,
          error: AppError(
            code: 'SERVER_ERROR',
            details: {'statusCode': statusCode},
          ),
        ),
      );
      return;
    }

    // If backend responded with structured error
    if (err.response?.data != null &&
        err.response?.data is Map<String, dynamic>) {
      try {
        final error = ErrorParser.parse(err.response!.data);

        handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            response: err.response,
            type: err.type,
            error: AppError(
              code: error.code,
              field: error.field,
              details: error.details,
              message: error.message,
            ),
          ),
        );
        return;
      } catch (_) {
        // parsing failed — fall through to generic handlers
      }
    }

    // Timeout
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          error: AppError(code: 'TIMEOUT'),
        ),
      );
      return;
    }

    // No internet
    if (err.type == DioExceptionType.connectionError) {
      handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          error: AppError(code: 'NO_INTERNET'),
        ),
      );
      return;
    }

    // Unknown
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        error: AppError(code: 'UNKNOWN_ERROR'),
      ),
    );
  }
}
