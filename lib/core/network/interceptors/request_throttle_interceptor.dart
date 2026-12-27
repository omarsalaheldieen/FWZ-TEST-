import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/services/logger/log.dart';

/// App-wide floor between identical GETs: the same read within [window]
/// reuses the last answer, and identical reads in flight share one request.
class RequestThrottleInterceptor extends Interceptor {
  /// `Options.extra` flag: this read must reach the server.
  static const bypass = 'throttle_bypass';

  static const _ownerKey = 'throttle_key';
  static const _waitKey = 'throttle_wait';
  static const _generationKey = 'throttle_generation';

  /// Same floor as the response cache.
  static const window = ApiCache.minRequestInterval;

  static final Map<String, _Recent> _recent = {};
  static final Map<String, Completer<Response<dynamic>>> _inFlight = {};

  /// Bumped on every clear: an answer to a read sent before it is returned
  /// to its caller but not remembered.
  static int _generation = 0;

  /// Forgets every answer; later reads never join requests sent before.
  static void clear() {
    _generation++;
    _recent.clear();
    _inFlight.clear();
  }

  static const _exemptPrefixes = [
    '/auth/',
    '/cart',
    '/checkout',
    '/orders/me/verify-payment',
    // Staff screens: live queues and scans.
    '/activations/assigned',
    '/raffle-draws',
    '/redemptions/review',
    '/entry-scans',
    '/feature-scans',
    '/ticket-features',
    '/users',
    '/scores/scan',
    '/scores/adjust',
  ];

  static bool _exempt(String path) {
    if (path == '/me') return true;
    // Staff operate roster: /activations/:id/participations(/next).
    if (path.startsWith('/activations/') && path.contains('/participations')) {
      return true;
    }
    return _exemptPrefixes.any(path.startsWith);
  }

  static String _keyOf(RequestOptions o) {
    final entries =
        o.queryParameters.entries.where((e) => e.value != null).toList()
          ..sort((a, b) => a.key.compareTo(b.key));
    final query = entries.map((e) => '${e.key}=${e.value}').join('&');
    final cache = ApiCache.instance;
    return '${cache.account ?? 'guest'}|${cache.lang}|${o.path}?$query';
  }

  static bool _isGet(RequestOptions o) => o.method.toUpperCase() == 'GET';

  static bool _isSuccess(Response<dynamic> r) {
    final status = r.statusCode ?? 0;
    return status >= 200 && status < 300;
  }

  /// The remembered answer, re-addressed to [options] so callers and
  /// interceptors see their own request.
  static Response<dynamic> _copy(Response<dynamic> r, RequestOptions options) {
    return Response<dynamic>(
      requestOptions: options,
      data: r.data,
      statusCode: r.statusCode,
      statusMessage: r.statusMessage,
      headers: r.headers,
      extra: r.extra,
    );
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isGet(options) ||
        options.extra[bypass] == true ||
        options.extra.containsKey(_ownerKey) ||
        _exempt(options.path)) {
      return handler.next(options);
    }

    final key = _keyOf(options);
    final recent = _recent[key];
    if (recent != null) {
      final age = DateTime.now().difference(recent.at);
      if (!age.isNegative && age < window) {
        log.debug('[Throttle] reused ${options.path} (${age.inSeconds}s old)');
        return handler.resolve(_copy(recent.response, options));
      }
      _recent.remove(key);
    }

    final pending = _inFlight[key];
    if (pending != null) {
      log.debug('[Throttle] joined ${options.path}');
      try {
        final response = await pending.future;
        return handler.resolve(_copy(response, options));
      } on DioException catch (e) {
        return handler.reject(e.copyWith(requestOptions: options));
      } catch (e) {
        return handler.reject(DioException(requestOptions: options, error: e));
      }
    }

    final wait = Completer<Response<dynamic>>();
    // No waiter yet: an error must not surface as unhandled.
    unawaited(wait.future.then((_) {}, onError: (_) {}));
    _inFlight[key] = wait;
    options.extra[_ownerKey] = key;
    options.extra[_waitKey] = wait;
    options.extra[_generationKey] = _generation;
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final options = response.requestOptions;
    if (!_isGet(options)) {
      // The server changed: no read may reuse an answer from before.
      if (_isSuccess(response)) clear();
    } else {
      _finish(options, response: response);
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (_isGet(err.requestOptions)) _finish(err.requestOptions, error: err);
    handler.next(err);
  }

  static void _finish(
    RequestOptions options, {
    Response<dynamic>? response,
    DioException? error,
  }) {
    final key = options.extra[_ownerKey] as String?;
    final wait = options.extra[_waitKey] as Completer<Response<dynamic>>?;
    if (key == null || wait == null) return;
    if (identical(_inFlight[key], wait)) _inFlight.remove(key);
    if (wait.isCompleted) return;
    if (response != null) {
      final current = options.extra[_generationKey] == _generation;
      if (current && _isSuccess(response)) {
        _recent[key] = _Recent(response, DateTime.now());
      }
      wait.complete(response);
    } else if (error != null) {
      wait.completeError(error);
    }
  }
}

class _Recent {
  _Recent(this.response, this.at);
  final Response<dynamic> response;
  final DateTime at;
}
