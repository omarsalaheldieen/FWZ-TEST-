import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/network/overload/server_overload.dart';
import 'package:fwz/core/network/services/auth_service.dart';
import 'package:fwz/core/network/session_restore_gate.dart';
import 'package:fwz/core/security/secure_storage_service.dart';

// Error codes that mean "business logic 401", NOT "expired token".
const _noRefreshCodes = {
  'AUTH_INVALID_CREDENTIALS',
  'AUTH_OTP_INVALID',
  'AUTH_ACCOUNT_LOCKED',
  'AUTH_LOGIN_LOCKED',
};

// Marks retried requests so they never re-enter the refresh loop.
const _retryKey = 'auth_retried';

const _refreshPath = '/auth/refresh';

// No refresh before these: login replaces the tokens, and logout sends the
// refresh token in its body (a refresh would rotate it away first).
const _noProactiveRefreshPaths = {'/auth/login', '/auth/logout'};

/// A DioException carrying an AppError and no response, so
/// ErrorInterceptor never re-parses stale response data.
DioException _syntheticError(RequestOptions options, String code) {
  return DioException(
    requestOptions: options,
    error: AppError(code: code),
  );
}

class AuthInterceptor extends Interceptor {
  final Dio dio;
  bool _isRefreshing = false;

  final List<({Completer<Response> completer, RequestOptions options})> _queue =
      [];

  AuthInterceptor(this.dio);

  // Request: attach the access token
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Refresh tokens rotate: wait out the launch session check so this
    // request can't start a second refresh beside it.
    await SessionRestoreGate.wait();
    // Refreshed shortly before expiry (one refresh app-wide, others wait),
    // so requests don't go out with an expired token and fail first.
    final token = _noProactiveRefreshPaths.contains(options.path)
        ? await SecureStorageService.getAccessToken()
        : await AuthService.freshAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  // Error: handle 401
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    // 1. Business-logic 401s (wrong password etc.) → straight through.
    final errBody = err.response?.data as Map<String, dynamic>?;
    final errorInfo = errBody?['error'] as Map<String, dynamic>?;
    final errorCode = errorInfo?['code'] as String?;
    if (errorCode != null && _noRefreshCodes.contains(errorCode)) {
      return handler.next(err);
    }

    // A launch session check may be rotating the tokens: let it finish, so
    // the stale-token retry below uses its result instead of refreshing.
    await SessionRestoreGate.wait();

    // 2. Already-retried requests → straight through, no second retry.
    if (err.requestOptions.extra[_retryKey] == true) {
      return handler.next(err);
    }

    // 3. The refresh call itself was rejected: the session is dead. Without
    //    this it joined its own queue and waited on itself forever.
    if (err.requestOptions.path.endsWith(_refreshPath)) {
      return handler.next(err);
    }

    // 4. Sent with an older token than the stored one (a refresh finished
    //    while it was in flight): retry once with the new token, no second
    //    refresh.
    if (!_isRefreshing && await _sentWithStaleToken(err.requestOptions)) {
      try {
        return handler.resolve(await _retry(err.requestOptions));
      } on DioException catch (retryErr) {
        return handler.next(retryErr);
      } catch (_) {
        return handler.next(
          _syntheticError(err.requestOptions, AppErrorCode.unknown),
        );
      }
    }

    // 5. Queue + refresh (one refresh for every concurrent 401).
    final completer = Completer<Response>();
    _queue.add((completer: completer, options: err.requestOptions));
    if (!_isRefreshing) unawaited(_refreshAndDrain());

    // Await this request's own completer.
    try {
      final response = await completer.future;
      return handler.resolve(response);
    } on DioException catch (retryErr) {
      // Already carries an AppError; forward it.
      return handler.next(retryErr);
    } catch (_) {
      return handler.next(
        _syntheticError(err.requestOptions, AppErrorCode.unknown),
      );
    }
  }

  Future<bool> _sentWithStaleToken(RequestOptions options) async {
    final sent = options.headers['Authorization'];
    if (sent is! String) return false;
    final current = await SecureStorageService.getAccessToken();
    return current != null && sent != 'Bearer $current';
  }

  // Refresh
  /// Refreshes once, then settles every queued request, including ones
  /// that join during replay.
  Future<void> _refreshAndDrain() async {
    _isRefreshing = true;
    try {
      final failure = await _refresh();
      while (_queue.isNotEmpty) {
        final batch = List.of(_queue);
        _queue.clear();
        for (final entry in batch) {
          if (failure != null) {
            _fail(entry.completer, failure(entry.options));
            continue;
          }
          try {
            _succeed(entry.completer, await _retry(entry.options));
          } on DioException catch (e) {
            _fail(entry.completer, e);
          } catch (_) {
            _fail(
              entry.completer,
              _syntheticError(entry.options, AppErrorCode.unknown),
            );
          }
        }
      }
    } finally {
      _isRefreshing = false;
    }
  }

  /// Shared POST /auth/refresh (AuthService). Null on success, else the
  /// error to hand each queued request.
  Future<DioException Function(RequestOptions)?> _refresh() async {
    DioException expired(RequestOptions o) =>
        _syntheticError(o, 'AUTH_SESSION_EXPIRED');
    try {
      final refreshed = await AuthService().refreshToken();
      return refreshed ? null : expired;
    } catch (e) {
      if (ServerOverload.isOverloadError(e)) {
        // The server is busy, not the session dead: keep the tokens and
        // fail the queued calls with the overload error.
        final overload = (e as DioException).error;
        return (o) => DioException(requestOptions: o, error: overload);
      }
      // Refresh failed: the session is expired.
      return expired;
    }
  }

  void _succeed(Completer<Response> completer, Response response) {
    if (!completer.isCompleted) completer.complete(response);
  }

  void _fail(Completer<Response> completer, Object error) {
    if (!completer.isCompleted) completer.completeError(error);
  }

  // Retry once with the fresh token
  Future<Response> _retry(RequestOptions original) async {
    final token = await SecureStorageService.getAccessToken();

    final options = original.copyWith(
      headers: {...original.headers, 'Authorization': 'Bearer $token'},
      extra: {...original.extra, _retryKey: true},
    );

    return dio.fetch(options);
  }
}
