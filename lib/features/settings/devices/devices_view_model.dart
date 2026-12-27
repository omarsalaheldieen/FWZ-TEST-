import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/data/models/user/session_model.dart';
import 'package:fwz/data/repositories/profile_repository.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

enum DevicesState { idle, loading, loaded, error }

/// Active sessions: load (current first), revoke one, or revoke all and sign
/// out.
class DevicesViewModel extends ChangeNotifier {
  final ProfileRepository _controller = ProfileRepository.instance;
  final AppStateProvider _appState;

  DevicesViewModel({required AppStateProvider appState}) : _appState = appState;

  // State
  DevicesState _state = DevicesState.idle;
  List<SessionModel> _sessions = [];
  String? _errorMessage;

  // IDs being revoked (per-card spinners)
  final Set<String> _revokingIds = {};

  bool _isRevokingAll = false;

  DevicesState get state => _state;
  List<SessionModel> get sessions => List.unmodifiable(_sessions);
  String? get errorMessage => _errorMessage;
  bool get isLoading => _state == DevicesState.loading; // Unused
  bool get isRevokingAll => _isRevokingAll;

  bool isRevoking(String id) => _revokingIds.contains(id);

  int get activeCount => _sessions.where((s) => !s.isCurrent).length; // Unused

  // Load sessions
  Future<void> loadSessions() async {
    _state = DevicesState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _sessions = await _controller.getSessions();

      // Current session first
      _sessions.sort((a, b) {
        if (a.isCurrent == b.isCurrent) return 0;
        return a.isCurrent ? -1 : 1;
      });

      _state = DevicesState.loaded;
    } catch (e, st) {
      AppLogger().error('[DevicesViewModel] loadSessions failed', e, st);
      // Null on purpose: the error view falls back to l10n.devicesLoadError
      _errorMessage = null;
      _state = DevicesState.error;
    }

    notifyListeners();
  }

  // Revoke one session
  Future<void> revokeSession(String sessionId, BuildContext context) async {
    _revokingIds.add(sessionId);
    notifyListeners();

    try {
      await _controller.revokeSession(sessionId);
      _sessions.removeWhere((s) => s.id == sessionId);
      AnalyticsService.logDeviceRemoved();
    } catch (e, st) {
      AppLogger().error('[DevicesViewModel] revokeSession failed', e, st);
      if (context.mounted) {
        _errorMessage = AppLocalizations.of(
          context,
        )!.devicesRevokeSessionFailed;
      }
    }

    _revokingIds.remove(sessionId);
    notifyListeners();
  }

  /// Revokes every session, then signs out like the normal sign-out.
  Future<void> revokeAllSessions(BuildContext context) async {
    _isRevokingAll = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _controller.revokeAllSessions();
      await _appState.signOut();
    } catch (e, st) {
      AppLogger().error('[DevicesViewModel] revokeAllSessions failed', e, st);
      if (context.mounted) {
        _errorMessage = AppLocalizations.of(context)!.devicesRevokeAllFailed;
      }
      _isRevokingAll = false;
      notifyListeners();
    }
  }

  // Retry on error
  Future<void> retry() => loadSessions();
}
