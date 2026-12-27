import 'package:dio/dio.dart';
import 'package:fwz/core/config/app_config.dart';
import 'package:fwz/core/network/api_version.dart';
import 'package:fwz/core/network/interceptors/auth_interceptor.dart';
import 'package:fwz/core/network/interceptors/error_interceptor.dart';
import 'package:fwz/core/network/interceptors/locale_interceptor.dart';
import 'package:fwz/core/network/interceptors/logging_interceptor.dart';
import 'package:fwz/core/network/interceptors/request_throttle_interceptor.dart';
import 'package:fwz/core/network/interceptors/retry_interceptor.dart';
import 'package:fwz/core/network/overload/server_overload.dart';
import 'package:fwz/features/server_down/view_model/server_down_view_model.dart';

/// One shared Dio, so every request uses a single token-refresh queue.
class DioClient {
  DioClient._(); // prevent instantiation

  /// Shared ServerDownViewModel, wired by AppBootstrap after createRouter().
  static final ServerDownViewModel serverDown = ServerDownViewModel();

  static final Dio dio = _createDio();

  static Dio _createDio() {
    final instance = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl + ApiVersion.v1.value,
        connectTimeout: AppConfig.connectTimeout,
        receiveTimeout: AppConfig.receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    instance.interceptors.addAll([
      // First: holds every request while the server is overloaded, and
      // turns SYSTEM_OVERLOADED into an AppError before Auth/Error see it.
      ServerOverloadInterceptor(),
      // Before Auth, so later interceptors see the Accept-Language header.
      LocaleInterceptor(),
      AuthInterceptor(instance),
      LoggingInterceptor(),
      ErrorInterceptor(serverDown: serverDown),
      RetryInterceptor(instance),
      // Last: 10 s floor between identical GETs (after Auth set the token;
      // retried / re-sent requests complete the original wait).
      RequestThrottleInterceptor(),
    ]);

    return instance;
  }
}
