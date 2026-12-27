import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:fwz/common/sheets/code_push_update_sheet.dart';
import 'package:fwz/core/app/providers/settings_provider.dart';
import 'package:fwz/core/app/providers/version_provider.dart';
import 'package:fwz/core/config/app_config.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

/// Shorebird over-the-air patches: checks on launch and resume, downloads
/// silently, then offers a restart once the user is on a top-level screen.
class CodePushService with WidgetsBindingObserver {
  CodePushService._();
  static final CodePushService instance = CodePushService._();

  /// ANSI-magenta log tag.
  static const _tag = '\x1B[35m[CodePushService]\x1B[0m';

  /// Resume checks inside this window after the last check are skipped.
  static const Duration _resumeCheckInterval = Duration(minutes: 15);

  /// Lets resume transitions and route pops settle before a sheet opens.
  static const Duration _promptDelay = Duration(seconds: 2);

  /// Build-time track override, e.g. --dart-define=CODE_PUSH_TRACK=beta.
  static const String _trackOverride = String.fromEnvironment(
    'CODE_PUSH_TRACK',
  );

  /// Native fresh-process restart (MainActivity, ProcessPhoenix).
  static const MethodChannel _restartChannel = MethodChannel(
    'com.fwz/app_restart',
  );

  final ShorebirdUpdater _updater = ShorebirdUpdater();

  /// Root navigator key, set by createRouter().
  GlobalKey<NavigatorState>? navigatorKey;

  bool _started = false;
  bool _checking = false;
  bool _sheetOpen = false;
  DateTime? _lastCheckAt;
  int? _currentPatch;
  int? _pendingPatch;
  int? _promptedPatch;

  /// Patch running now; null on the base release or when unavailable.
  int? get currentPatchNumber => _currentPatch;

  /// Downloaded patch that applies on the next cold start.
  int? get pendingPatchNumber => _pendingPatch;

  /// Track matches the git branch: staging builds read `staging`,
  /// production builds read `production`.
  UpdateTrack get track {
    if (_trackOverride.isNotEmpty) return UpdateTrack(_trackOverride);
    return UpdateTrack(AppConfig.isProd ? 'production' : 'staging');
  }

  /// Only Android can relaunch itself; iOS users reopen the app.
  bool get canRestartInApp => !kIsWeb && Platform.isAndroid;

  /// The downloaded patch reaches the server's required patch number.
  bool get _isCritical {
    final required = SettingsProvider.instance.codePushRequiredPatch;
    final pending = _pendingPatch;
    if (required <= 0 || pending == null) return false;
    return (_currentPatch ?? 0) < required && pending >= required;
  }

  /// Idempotent; call once the root navigator exists.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    if (!_updater.isAvailable) {
      log.info('$_tag unavailable (debug run or not a Shorebird release)');
      return;
    }
    WidgetsBinding.instance.addObserver(this);
    _currentPatch = await _readPatchNumber(_updater.readCurrentPatch);
    log.info('$_tag started — track=${track.name} patch=$_currentPatch');
    await _check(trigger: 'launch');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (_pendingPatch != null) _maybePrompt();
    final last = _lastCheckAt;
    if (last != null &&
        DateTime.now().difference(last) < _resumeCheckInterval) {
      return;
    }
    unawaited(_check(trigger: 'resume'));
  }

  Future<void> _check({required String trigger}) async {
    if (_checking) return;
    _checking = true;
    _lastCheckAt = DateTime.now();
    try {
      final status = await _updater.checkForUpdate(track: track);
      log.info('$_tag check ($trigger) → ${status.name}');
      switch (status) {
        case UpdateStatus.outdated:
          await _download();
        case UpdateStatus.restartRequired:
          await _onPatchReady();
        default:
          break;
      }
    } catch (e, st) {
      log.error('$_tag check ($trigger) failed', e, st);
      unawaited(
        AnalyticsService.logCodePushFailed(
          stage: 'check',
          reason: e.runtimeType.toString(),
          track: track.name,
        ),
      );
    } finally {
      _checking = false;
    }
  }

  Future<void> _download() async {
    final watch = Stopwatch()..start();
    try {
      await _updater.update(track: track);
    } on UpdateException catch (e) {
      log.warning('$_tag download failed: ${e.reason.name} — ${e.message}');
      unawaited(
        AnalyticsService.logCodePushFailed(
          stage: 'download',
          reason: e.reason.name,
          track: track.name,
        ),
      );
      return;
    }
    await _onPatchReady(downloadMs: watch.elapsedMilliseconds);
  }

  Future<void> _onPatchReady({int? downloadMs}) async {
    final next = await _readPatchNumber(_updater.readNextPatch);
    if (next == null) return;
    if (next != _pendingPatch) {
      _pendingPatch = next;
      log.info('$_tag patch $next downloaded — applies on restart');
      unawaited(
        AnalyticsService.logCodePushDownloaded(
          patchNumber: next,
          track: track.name,
          downloadMs: downloadMs,
        ),
      );
    }
    _maybePrompt();
  }

  Future<int?> _readPatchNumber(Future<Patch?> Function() read) async {
    try {
      return (await read())?.number;
    } catch (e) {
      log.warning('$_tag reading patch failed: $e');
      return null;
    }
  }

  /// Shows the restart sheet once per patch (every resume when critical).
  void _maybePrompt() {
    final patch = _pendingPatch;
    if (patch == null || _sheetOpen) return;
    final critical = _isCritical;
    if (!critical && _promptedPatch == patch) return;

    Future.delayed(_promptDelay, () {
      final navigator = navigatorKey?.currentState;
      final context = navigatorKey?.currentContext;
      if (navigator == null || context == null || !context.mounted) return;
      if (_sheetOpen) return;
      if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }
      // Force-update page owns the screen; the store build wins.
      if (VersionProvider.instance.mustForceUpdate) return;
      // Pushed page, sheet or overlay open: retry on the next resume.
      if (navigator.canPop()) {
        log.info('$_tag prompt deferred — a route is open');
        return;
      }

      _promptedPatch = patch;
      _sheetOpen = true;
      unawaited(
        AnalyticsService.logCodePushPromptShown(
          patchNumber: patch,
          critical: critical,
        ),
      );
      CodePushUpdateSheet.show(
        context,
        critical: critical,
        canRestart: canRestartInApp,
        onRestart: restartNow,
      ).whenComplete(() => _sheetOpen = false);
    });
  }

  /// Relaunches the app so the downloaded patch boots (Android only).
  Future<void> restartNow() async {
    unawaited(
      AnalyticsService.logCodePushRestartTapped(
        patchNumber: _pendingPatch ?? 0,
      ),
    );
    if (!canRestartInApp) return;
    try {
      await _restartChannel.invokeMethod<bool>('restart');
    } catch (e, st) {
      log.error('$_tag restart failed', e, st);
    }
  }
}
