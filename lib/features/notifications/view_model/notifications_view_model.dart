import 'package:fwz/core/app/providers/notification_provider.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/features/notifications/model/notification_card_model.dart';
import 'package:material_ui/material_ui.dart';

/// Thin layer over NotificationProvider: builds card models (needs the theme),
/// proxies load/mark-read and owns the mark-all-read error.
class NotificationsViewModel extends ChangeNotifier {
  NotificationsViewModel(this._provider) {
    _provider.addListener(_onProviderChanged);
  }

  final NotificationProvider _provider;

  // Derived state from provider
  int get unreadCount => _provider.unreadCount;
  bool get isLoading => _provider.isLoading;
  bool get isMarkingAll => _provider.isMarkingAll;
  String? get errorRaw => _provider.error;

  // Card models
  List<NotificationCardModel> _cards = const [];
  List<NotificationCardModel> get cards => _cards;

  /// Maps the raw list to card models; the page calls it on every build.
  void buildCards(AppThemeColors colors) {
    final raw = _provider.notifications;
    _cards = raw
        .map((n) => NotificationCardModel.from(n, colors: colors))
        .toList(growable: false);
    // No notifyListeners(): this runs inside build().
  }

  // Actions
  Future<void> load() => _provider.load();

  Future<void> onMarkAllRead(BuildContext context) async {
    final success = await _provider.markAllRead();
    if (!success && context.mounted) {
      _markAllError = AppErrorMapper.map(
        AppError(code: AppErrorCode.unknown),
        context,
      );
      notifyListeners();
    }
  }

  /// Fire-and-forget (optimistic); no loading state on the card.
  void onTapNotification(String id) {
    _provider.markRead(id);
  }

  // Localized error (mark-all-read failure only)
  String? _markAllError;
  String? get markAllError => _markAllError;

  void clearMarkAllError() {
    _markAllError = null;
    notifyListeners();
  }

  // Forward provider changes to the page
  void _onProviderChanged() => notifyListeners();

  @override
  void dispose() {
    _provider.removeListener(_onProviderChanged);
    super.dispose();
  }
}
