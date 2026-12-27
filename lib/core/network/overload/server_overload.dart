import 'dart:async';
import 'dart:io' show HttpDate;
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/services/logger/log.dart';

/// App-wide back-off for `SYSTEM_OVERLOADED`: no request leaves the app
/// until `retryAfter` has passed. [value] is when the block ends, or null.
class ServerOverload extends ValueNotifier<DateTime?> {
  ServerOverload._() : super(null);
  static final ServerOverload instance = ServerOverload._();

  /// Used when the response carries no usable `retryAfter`.
  static const fallbackRetryAfter = Duration(seconds: 10);

  /// Upper bound so a malformed value can't lock the app for hours.
  static const maxRetryAfter = Duration(minutes: 10);

  Timer? _clearTimer;

  /// Monotonic clock for the block (immune to device-time changes).
  final Stopwatch _clock = Stopwatch();
  Duration _blockFor = Duration.zero;

  bool get isBlocked => value != null && remaining > Duration.zero;

  /// Time left in the current block; zero when not blocked.
  Duration get remaining {
    if (value == null) return Duration.zero;
    final left = _blockFor - _clock.elapsed;
    return left.isNegative ? Duration.zero : left;
  }

  /// Seconds left, rounded up (what the user is shown).
  int get remainingSeconds => (remaining.inMilliseconds / 1000).ceil();

  /// Starts (or extends) the block for [retryAfter]. A shorter value never
  /// shortens a running block.
  void trip(Duration retryAfter) {
    if (retryAfter <= remaining) return;
    log.warning(
      '[ServerOverload] SYSTEM_OVERLOADED — holding requests for '
      '${retryAfter.inSeconds}s',
    );
    _clearTimer?.cancel();
    _clearTimer = Timer(retryAfter, _clear);
    _blockFor = retryAfter;
    _clock
      ..reset()
      ..start();
    value = DateTime.now().add(retryAfter);
  }

  void _clear() {
    _clearTimer = null;
    _clock.stop();
    if (value == null) return;
    log.info('[ServerOverload] block over — requests allowed again');
    value = null;
  }

  /// Random 0–[max] delay for automatic retries after a block, so many
  /// clients told the same `retryAfter` don't all return at once.
  static Duration jitter({Duration max = const Duration(milliseconds: 1500)}) =>
      Duration(milliseconds: math.Random().nextInt(max.inMilliseconds + 1));

  // Detection
  /// True when [error] (an AppError, or a DioException carrying one) is
  /// `SYSTEM_OVERLOADED`.
  static bool isOverloadError(Object? error) {
    final appError = error is DioException ? error.error : error;
    return appError is AppError &&
        appError.code == AppErrorCode.systemOverloaded;
  }

  /// True when [response] is the server's `SYSTEM_OVERLOADED` error.
  static bool isOverloadResponse(Response<dynamic>? response) {
    final error = _errorMap(response?.data);
    return error?['code'] == AppErrorCode.systemOverloaded;
  }

  /// `retryAfter` from the body, else the `Retry-After` header, else
  /// [fallbackRetryAfter]; clamped to 1s–[maxRetryAfter].
  static Duration retryAfterOf(Response<dynamic>? response) {
    final data = response?.data;
    final error = _errorMap(data);
    final details = error?['details'];
    final raw =
        (data is Map ? data['retryAfter'] : null) ??
        error?['retryAfter'] ??
        (details is Map ? details['retryAfter'] : null);

    final seconds =
        _seconds(raw) ?? _headerSeconds(response?.headers.value('retry-after'));
    if (seconds == null) return fallbackRetryAfter;
    final clamped = seconds.clamp(1, maxRetryAfter.inSeconds);
    return Duration(seconds: clamped);
  }

  static Map<dynamic, dynamic>? _errorMap(Object? data) {
    if (data is! Map) return null;
    final error = data['error'];
    return error is Map ? error : null;
  }

  static int? _seconds(Object? raw) {
    if (raw is num) return raw.ceil();
    if (raw is String) return num.tryParse(raw.trim())?.ceil();
    return null;
  }

  static int? _headerSeconds(String? header) {
    if (header == null || header.trim().isEmpty) return null;
    final asNumber = _seconds(header);
    if (asNumber != null) return asNumber;
    try {
      final at = HttpDate.parse(header.trim());
      return at.difference(DateTime.now().toUtc()).inSeconds;
    } catch (_) {
      return null;
    }
  }
}

/// First interceptor on every Dio: rejects locally while blocked, and
/// turns a `SYSTEM_OVERLOADED` response into a block plus an [AppError].
class ServerOverloadInterceptor extends Interceptor {
  final ServerOverload _guard;

  ServerOverloadInterceptor({ServerOverload? guard})
    : _guard = guard ?? ServerOverload.instance;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!_guard.isBlocked) return handler.next(options);
    handler.reject(
      DioException(
        requestOptions: options,
        type: DioExceptionType.cancel,
        message: 'Held: server overloaded',
        error: overloadError(_guard.remainingSeconds),
      ),
    );
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final response = err.response;
    if (!ServerOverload.isOverloadResponse(response)) return handler.next(err);

    final retryAfter = ServerOverload.retryAfterOf(response);
    _guard.trip(retryAfter);
    final body = response?.data;
    handler.next(
      DioException(
        requestOptions: err.requestOptions,
        response: response,
        type: err.type,
        message: err.message,
        error: overloadError(
          retryAfter.inSeconds,
          message: body is Map ? body['message'] as String? : null,
        ),
      ),
    );
  }

  /// The error every caller receives, from the server or held locally.
  static AppError overloadError(int retryAfterSeconds, {String? message}) =>
      AppError(
        code: AppErrorCode.systemOverloaded,
        details: {'retryAfter': retryAfterSeconds},
        message: message,
      );
}
