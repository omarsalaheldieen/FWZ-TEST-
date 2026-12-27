import 'dart:async';
import 'dart:io' show File, Platform;
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:fwz/data/models/participation/participation_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:live_activities/live_activities.dart';
import 'package:live_activities/models/live_activity_file.dart';
import 'package:path_provider/path_provider.dart';

/// Foreground-task entry point (top-level). The handler is a no-op: the
/// service only keeps the process alive and hosts the notification.
@pragma('vm:entry-point')
void queueLiveSurfaceTaskCallback() {
  FlutterForegroundTask.setTaskHandler(_QueueSurfaceTaskHandler());
}

class _QueueSurfaceTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {}

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}
}

// Display mode
enum _QueueMode { playing, called, queuedStrip, single }

class _QueuePick {
  final _QueueMode mode;

  /// The single participation to render; null for queuedStrip.
  final ParticipationModel? primary;

  /// Every still-QUEUED participation (queuedStrip only), oldest first.
  final List<ParticipationModel> queued;

  const _QueuePick._(this.mode, this.primary, this.queued);

  factory _QueuePick.single(_QueueMode mode, ParticipationModel p) =>
      _QueuePick._(mode, p, const []);

  factory _QueuePick.strip(List<ParticipationModel> queued) =>
      _QueuePick._(_QueueMode.queuedStrip, null, queued);
}

/// Priority: playing, then called, then a strip of queued icons; anything
/// else (e.g. the COMPLETED result flash) gets a single card.
_QueuePick _pickQueueDisplay(List<ParticipationModel> participations) {
  ParticipationModel? playing;
  ParticipationModel? called;
  final queued = <ParticipationModel>[];

  for (final p in participations) {
    switch (p.status) {
      case ParticipationStatus.playing:
        playing ??= p;
        break;
      case ParticipationStatus.waitingArea:
        called ??= p;
        break;
      case ParticipationStatus.queued:
        queued.add(p);
        break;
      default:
        // Terminal statuses use the single-card fallback below.
        break;
    }
  }

  if (playing != null) return _QueuePick.single(_QueueMode.playing, playing);
  if (called != null) return _QueuePick.single(_QueueMode.called, called);
  if (queued.isNotEmpty) return _QueuePick.strip(queued);
  // Fallback, e.g. the COMPLETED result flash (never an empty list).
  return _QueuePick.single(_QueueMode.single, participations.first);
}

/// Mirrors active queue participations onto the OS surfaces: an Android
/// foreground-service notification and one iOS Live Activity.
class QueueLiveSurface {
  QueueLiveSurface._();
  static final QueueLiveSurface instance = QueueLiveSurface._();

  /// ANSI-yellow log tag.
  static const _tag = '\x1B[33m[QueueLiveSurface]\x1B[0m';

  /// Must match the Xcode App Group of Runner and the widget extension.
  static const _appGroupId = 'group.com.fwz.liveactivity';

  static const _serviceId = 257;

  /// Renders the custom notification; mirrors MainActivity.kt.
  static const _androidChannel = MethodChannel('com.fwz/queue_notification');

  /// Kill switch: false falls back to the plain foreground notification.
  static const _customNotificationEnabled = true;

  bool _androidInited = false;
  bool _androidRunning = false;

  /// Cache of downloaded game-image file paths, keyed by source URL, so a
  /// re-render for the same activation doesn't re-download.
  final Map<String, String> _imagePathCache = {};

  /// Last good image path per activation (/participations/me has no image).
  final Map<String, String> _lastImagePathByActivation = {};

  final LiveActivities _liveActivities = LiveActivities();
  bool _iosInited = false;

  /// The single Live Activity's id, used by [_endIos].
  String? _iosActivityId;

  /// Constant ActivityKit key: one Activity for the whole app.
  static const _iosActivityKey = 'fwz-queue-live';

  bool get _isAndroid => !kIsWeb && Platform.isAndroid;
  bool get _isIos => !kIsWeb && Platform.isIOS;

  // Entry point
  /// Mirrors the full set of active participations; an empty list tears
  /// everything down. Never throws.
  Future<void> sync(List<ParticipationModel> participations) async {
    try {
      if (participations.isEmpty) {
        await _stopAndroid();
        await _endIos();
        return;
      }
      await _syncAndroid(participations);
      await _syncIos(participations);
    } catch (e, st) {
      log.error('$_tag sync failed', e, st);
    }
  }

  // Localized surface text
  String _statusText(ParticipationModel p) {
    final l10n = _l10n();
    switch (p.status) {
      case ParticipationStatus.waitingArea:
        return l10n.activationsQueueWaitingArea;
      case ParticipationStatus.playing:
        return l10n.activationsQueuePlaying;
      case ParticipationStatus.completed:
        // Shown during the brief result flash before teardown.
        switch (p.result) {
          case ParticipationResult.win:
            return l10n.activationsResultWin;
          case ParticipationResult.lose:
            return l10n.activationsResultLose;
          case ParticipationResult.draw:
            return l10n.activationsResultDraw;
          default:
            return l10n.activationsQueuePlaying;
        }
      case ParticipationStatus.queued:
      default:
        return l10n.activationsInQueuePosition('${p.queueNumber ?? '-'}');
    }
  }

  AppLocalizations _l10n() {
    try {
      return lookupAppLocalizations(PlatformDispatcher.instance.locale);
    } catch (_) {
      return lookupAppLocalizations(const Locale('en'));
    }
  }

  // Android foreground service notification
  Future<void> _syncAndroid(List<ParticipationModel> participations) async {
    if (!_isAndroid) return;

    // Set first so the native engine survives while a queue is active.
    unawaited(_setAndroidActiveQueueFlag(true));

    if (!_androidInited) {
      FlutterForegroundTask.init(
        androidNotificationOptions: AndroidNotificationOptions(
          channelId: 'fwz_queue_live',
          channelName: _l10n().queueChannelName,
          channelDescription: _l10n().queueChannelDescription,
          channelImportance: NotificationChannelImportance.LOW,
          priority: NotificationPriority.LOW,
        ),
        iosNotificationOptions: const IOSNotificationOptions(
          showNotification: false,
          playSound: false,
        ),
        foregroundTaskOptions: ForegroundTaskOptions(
          eventAction: ForegroundTaskEventAction.nothing(),
          autoRunOnBoot: false,
          allowWakeLock: true,
          allowWifiLock: true,
        ),
      );
      _androidInited = true;
    }

    if (!_androidRunning) {
      final first = participations.first;
      // Plain notification first; the native side then re-renders it.
      await FlutterForegroundTask.startService(
        serviceId: _serviceId,
        notificationTitle: first.activationName ?? 'FWZ',
        notificationText: _statusText(first),
        callback: queueLiveSurfaceTaskCallback,
      );
      _androidRunning = true;
      log.info('$_tag foreground service started');
    }

    await _renderAndroid(_pickQueueDisplay(participations));
  }

  /// Renders the picked display mode.
  Future<void> _renderAndroid(_QueuePick pick) async {
    final l10n = _l10n();

    // Kill switch: update the plain notification only.
    if (!_customNotificationEnabled) {
      final text = pick.mode == _QueueMode.queuedStrip
          ? '${l10n.myQueuesStatusQueued} · ${pick.queued.length}'
          : _statusText(pick.primary!);
      await FlutterForegroundTask.updateService(
        notificationTitle: 'FWZ',
        notificationText: text,
      );
      return;
    }

    try {
      final args = await _buildAndroidArgs(pick);
      await _androidChannel.invokeMethod<bool>('updateQueueNotification', args);
      log.info('$_tag custom notification updated — mode=${args['mode']}');
    } catch (e, st) {
      // Cosmetic — the plain foreground notification is still showing.
      log.error('$_tag custom notification update failed', e, st);
    }
  }

  /// `updateQueueNotification` payload; its shape depends on `mode`. The
  /// colors live in the Kotlin drawables, not here.
  Future<Map<String, dynamic>> _buildAndroidArgs(_QueuePick pick) async {
    final l10n = _l10n();

    if (pick.mode == _QueueMode.queuedStrip) {
      const maxIcons = 5;
      final shown = pick.queued.take(maxIcons).toList();
      final items = <Map<String, dynamic>>[];
      for (final p in shown) {
        items.add({
          'name': p.activationName ?? 'FWZ',
          'imagePath': await _resolveImage(p),
        });
      }
      return {
        'mode': 'QUEUED_STRIP',
        'queuedTitle': l10n.myQueuesStatusQueued,
        'items': items,
        'overflowCount': pick.queued.length > maxIcons
            ? pick.queued.length - maxIcons
            : 0,
      };
    }

    final p = pick.primary!;
    final badgeLabel = switch (pick.mode) {
      _QueueMode.playing => l10n.activationsStatusPlaying,
      _QueueMode.called => l10n.myQueuesStatusCalled,
      _ => _statusText(p),
    };

    return {
      'mode': switch (pick.mode) {
        _QueueMode.playing => 'PLAYING',
        _QueueMode.called => 'CALLED',
        _ => 'SINGLE',
      },
      'title': p.activationName ?? 'FWZ',
      'subtitle': l10n.myQueuesQueueNumber('${p.queueNumber ?? '-'}'),
      'badgeLabel': badgeLabel,
      'imagePath': await _resolveImage(p),
    };
  }

  /// Fresh download, else the last good path for that activation, else null.
  Future<String?> _resolveImage(ParticipationModel p) async {
    final fresh = await _downloadImage(p.activationThumbnail);
    if (fresh != null) _lastImagePathByActivation[p.activationId] = fresh;
    return fresh ?? _lastImagePathByActivation[p.activationId];
  }

  /// Downloads [url] to a cache file and returns its path (or null). Cached
  /// by URL for the session so re-renders don't re-fetch.
  Future<String?> _downloadImage(String? url) async {
    if (url == null || url.isEmpty) return null;
    final cached = _imagePathCache[url];
    if (cached != null && File(cached).existsSync()) return cached;
    try {
      final dir = await getTemporaryDirectory();
      final file = '${dir.path}/fwz_queue_${url.hashCode.toUnsigned(32)}.img';
      if (File(file).existsSync()) {
        _imagePathCache[url] = file;
        return file;
      }
      final resp = await Dio().get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = resp.data;
      if (bytes == null) return null;
      await File(file).writeAsBytes(bytes);
      _imagePathCache[url] = file;
      return file;
    } catch (e, st) {
      log.error('$_tag image download failed', e, st);
      return null;
    }
  }

  Future<void> _stopAndroid() async {
    // Always clear the flag so it can never get stuck true.
    unawaited(_setAndroidActiveQueueFlag(false));
    if (!_isAndroid || !_androidRunning) return;
    // Cancel the custom notification (id 258); stopService clears only 257.
    if (_customNotificationEnabled) {
      try {
        await _androidChannel.invokeMethod<bool>('cancelQueueNotification');
      } catch (e, st) {
        log.error('$_tag custom notification cancel failed', e, st);
      }
    }
    await FlutterForegroundTask.stopService();
    _androidRunning = false;
    _lastImagePathByActivation.clear(); // fresh image resolution next session
    log.info('$_tag foreground service stopped');
  }

  /// Tells MainActivity.kt whether a queue is active, so the Dart engine
  /// survives the Activity being destroyed (e.g. swiped from Recents).
  Future<void> _setAndroidActiveQueueFlag(bool active) async {
    if (!_isAndroid) return;
    try {
      await _androidChannel.invokeMethod<bool>('setActiveQueueState', {
        'active': active,
      });
    } catch (e, st) {
      log.error('$_tag setActiveQueueState failed', e, st);
    }
  }

  // iOS Live Activity (Dynamic Island and lock screen)
  Future<void> _syncIos(List<ParticipationModel> participations) async {
    if (!_isIos) return;
    try {
      if (!_iosInited) {
        await _liveActivities.init(appGroupId: _appGroupId);
        _iosInited = true;
      }
      final enabled = await _liveActivities.areActivitiesEnabled();
      if (!enabled) return; // <16.1, user-disabled, or extension missing

      final pick = _pickQueueDisplay(participations);
      final data = await _buildIosData(pick);

      // Always createOrUpdate with the constant key (resyncs after relaunch).
      final activityId = await _liveActivities.createOrUpdateActivity(
        _iosActivityKey,
        data,
      );
      _iosActivityId = activityId;
      log.info(
        "$_tag live activity synced — $activityId (mode=${data['mode']})",
      );
    } catch (e, st) {
      // Soft no-op until the iOS widget extension is set up.
      log.error('$_tag live activity unavailable (extension pending?)', e, st);
    }
  }

  /// ActivityKit content state; keys must match FwzQueueLiveActivity.swift's
  /// QueueData. The plugin downloads the images itself.
  Future<Map<String, dynamic>> _buildIosData(_QueuePick pick) async {
    final l10n = _l10n();
    final data = <String, dynamic>{'appName': 'FWZ'};

    if (pick.mode == _QueueMode.queuedStrip) {
      const maxIcons = 5;
      final shown = pick.queued.take(maxIcons).toList();
      data['mode'] = 'QUEUED_STRIP';
      data['queuedTitle'] = l10n.myQueuesStatusQueued;
      data['queuedCount'] = pick.queued.length;
      data['queuedOverflow'] = pick.queued.length > maxIcons
          ? pick.queued.length - maxIcons
          : 0;
      for (var i = 0; i < shown.length; i++) {
        final item = shown[i];
        data['queuedName$i'] = item.activationName ?? 'FWZ';
        final thumb = item.activationThumbnail;
        if (thumb != null && thumb.isNotEmpty) {
          // resizeFactor keeps the image under the 4 KB island limit.
          data['queuedImage$i'] = LiveActivityFileFromUrl.image(
            thumb,
            imageOptions: LiveActivityImageFileOptions(resizeFactor: 0.5),
          );
        }
      }
      return data;
    }

    final p = pick.primary!;
    data['mode'] = switch (pick.mode) {
      _QueueMode.playing => 'PLAYING',
      _QueueMode.called => 'CALLED',
      _ => 'SINGLE',
    };
    data['activationName'] = p.activationName ?? 'FWZ';
    data['queueNumber'] = p.queueNumber ?? 0;
    data['badgeLabel'] = switch (pick.mode) {
      _QueueMode.playing => l10n.activationsStatusPlaying,
      _QueueMode.called => l10n.myQueuesStatusCalled,
      _ => _statusText(p),
    };
    final thumb = p.activationThumbnail;
    if (thumb != null && thumb.isNotEmpty) {
      data['activationImage'] = LiveActivityFileFromUrl.image(
        thumb,
        imageOptions: LiveActivityImageFileOptions(resizeFactor: 0.5),
      );
    }
    return data;
  }

  Future<void> _endIos() async {
    if (!_isIos) return;
    try {
      final id = _iosActivityId;
      _iosActivityId = null;
      if (id != null) {
        await _liveActivities.endActivity(id);
      }
      // endAllActivities also skips iOS's post-end "stale" grace window.
      await _liveActivities.endAllActivities();
      log.info('$_tag live activity ended (all dismissed)');
    } catch (e, st) {
      log.error('$_tag live activity end failed', e, st);
    }
  }
}
