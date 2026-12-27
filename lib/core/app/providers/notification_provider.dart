import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fwz/core/cache/api_cache.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/network/api_endpoints.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/data/models/notification/notification_model.dart';
import 'package:fwz/data/repositories/notification_repository.dart';
import 'package:material_ui/material_ui.dart';

class NotificationProvider extends ChangeNotifier {
  NotificationProvider._();
  static final NotificationProvider instance = NotificationProvider._();

  final NotificationRepository _repo = NotificationRepository.instance;

  // State
  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  bool _isMarkingAll = false;
  String? _error;

  List<NotificationModel> get notifications =>
      List.unmodifiable(_notifications);
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  bool get isMarkingAll => _isMarkingAll;
  String? get error => _error;

  // Load
  /// Fetches the list and the unread count in parallel.
  Future<void> load() async {
    // Saved list first (instant), then the server's; no loading state over
    // a list already shown.
    if (_notifications.isEmpty) {
      final saved = await _repo.peekNotifications();
      if (saved != null && _notifications.isEmpty) {
        _notifications = saved.data.notifications;
      }
    }
    _isLoading = _notifications.isEmpty;
    _error = null;
    notifyListeners();

    try {
      // Started together, awaited separately to keep both results typed.
      // The list has no fresh window: always the server.
      final notificationsFuture = _repo.getNotifications(force: true);
      final unreadCountFuture = _repo.getUnreadCount();

      final listResponse = await notificationsFuture;
      final count = await unreadCountFuture;

      _notifications = listResponse.notifications;
      _unreadCount = count;
    } on DioException catch (e) {
      final inner = e.error;
      if (inner is AppError) {
        AppLogger().error('NotificationProvider.load: ${inner.code}');
      } else {
        AppLogger().error('NotificationProvider.load: DioException', e);
      }
      _error = 'load_failed';
    } catch (e) {
      AppLogger().error('NotificationProvider.load: unexpected', e);
      _error = 'load_failed';
    } finally {
      _isLoading = false;
      notifyListeners();
      _syncBadge();
    }
  }

  // Unread count
  /// Updates the unread count only; overlapping callers share one request.
  Future<void> refreshUnread() => _unreadInFlight ??= _fetchUnread()
      .whenComplete(() => _unreadInFlight = null);

  Future<void>? _unreadInFlight;

  Future<void> _fetchUnread() async {
    try {
      _unreadCount = await _repo.getUnreadCount();
      notifyListeners();
      _syncBadge();
    } catch (e) {
      // Silent — badge just stays at its previous value
      AppLogger().warning(
        'NotificationProvider.refreshUnread: failed silently — $e',
      );
    }
  }

  // Mark all read
  Future<bool> markAllRead() async {
    if (_isMarkingAll) return false;
    _isMarkingAll = true;
    notifyListeners();

    try {
      await _repo.markAllRead();
      _dropSavedList();
      _notifications = _notifications
          .map((n) => n.isRead ? n : n.copyAsRead())
          .toList();
      _unreadCount = 0;
      _syncBadge();
      return true;
    } catch (e) {
      AppLogger().error('NotificationProvider.markAllRead: failed', e);
      return false;
    } finally {
      _isMarkingAll = false;
      notifyListeners();
    }
  }

  // Mark one read
  Future<void> markRead(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index == -1) return;
    if (_notifications[index].isRead) return;

    // Optimistic update
    final updated = List<NotificationModel>.from(_notifications);
    updated[index] = updated[index].copyAsRead();
    _notifications = updated;
    if (_unreadCount > 0) _unreadCount--;
    notifyListeners();
    _syncBadge();
    _dropSavedList();

    try {
      await _repo.markRead(id);
      // Server confirmed — patch with the authoritative model from API
      final serverModel = await _repo.markRead(id);
      final serverIndex = _notifications.indexWhere((n) => n.id == id);
      if (serverIndex != -1) {
        final patched = List<NotificationModel>.from(_notifications);
        patched[serverIndex] = serverModel;
        _notifications = patched;
        notifyListeners();
      }
    } catch (e) {
      // Keep the optimistic update — UI already shows it as read
      AppLogger().warning(
        'NotificationProvider.markRead($id): server call failed — $e',
      );
    }
  }

  // Reset (on sign-out)
  /// A read changed the list: its saved copy must not show it unread on
  /// the next open.
  void _dropSavedList() =>
      unawaited(ApiCache.instance.invalidatePath(ApiEndpoints.notifications));

  void reset() {
    _notifications = [];
    _unreadCount = 0;
    _isLoading = false;
    _isMarkingAll = false;
    _error = null;
    notifyListeners();
    _syncBadge();
  }

  // Badge sync
  void _syncBadge() {
    PushNotificationBadgeSync.update(_unreadCount);
  }
}

/// Badge-update indirection that avoids importing PushNotificationService.
class PushNotificationBadgeSync {
  static Future<void> Function(int count)? _handler;

  /// Set by PushNotificationService.initEarly() to the real badge API.
  static void register(Future<void> Function(int count) handler) {
    _handler = handler;
  }

  /// Called by NotificationProvider whenever _unreadCount changes.
  /// Fire-and-forget — badge update is non-critical, no need to await.
  static void update(int count) {
    _handler?.call(count);
  }
}
