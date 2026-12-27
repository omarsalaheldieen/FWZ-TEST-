import 'package:fwz/core/app/providers/participation_provider.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/core/utils/app_l10n.dart';
import 'package:fwz/data/models/activation/activation_model.dart';
import 'package:fwz/data/repositories/activation_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Join/leave outcome, so the view picks the localized message.
enum JoinLeaveOutcome {
  /// Action succeeded (or was a no-op that needs no feedback).
  success,

  /// Blocked locally: activation is in cooldown.
  coolingDown,

  /// Blocked locally: user is PLAYING and cannot leave.
  cannotLeaveWhilePlaying,

  /// A join REST call failed.
  joinFailed,

  /// A leave REST call failed.
  leaveFailed,
}

/// Activation detail sheet state; fetches GET /activations/:id directly.
class ActivationDetailViewModel extends ChangeNotifier {
  final String activationId;
  final ActivationRepository _repo;

  ActivationDetailViewModel({
    required this.activationId,
    ActivationRepository? repository,
  }) : _repo = repository ?? ActivationRepository.instance {
    _fetch();
  }

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null && !_isLoading;

  ActivationModel? _activation;
  ActivationModel? get activation => _activation;
  bool get hasData => _activation != null;

  Future<void> retry() => _fetch();

  Future<void> _fetch() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _activation = await _repo.getActivationById(activationId);
      _errorMessage = null;
    } catch (e, st) {
      AppLogger().error('[ActivationDetailViewModel] load failed', e, st);
      _errorMessage = appL10n().activationLoadError;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Join / leave: the VM decides join vs leave and passes the branding the
  // detail already has (POST /participations omits name/image).
  /// True if the user's active participation is for THIS activation.
  bool isJoinedHere(ParticipationProvider participation) =>
      participation.isActiveFor(activationId);

  /// Runs the correct action for the current state and returns an outcome
  /// the view maps to a localized message. Never throws.
  Future<JoinLeaveOutcome> joinOrLeave(
    ParticipationProvider participation,
  ) async {
    final joined = participation.isActiveFor(activationId);

    // Never attempt to leave while PLAYING — the server rejects it; the
    // footer also hides the button, but guard the action too.
    if (joined && participation.isPlayingFor(activationId)) {
      return JoinLeaveOutcome.cannotLeaveWhilePlaying;
    }

    final error = joined
        ? await participation.leave(activationId)
        : await participation.join(
            activationId,
            activationName: _activation?.name,
            activationThumbnail: _activation?.displayImage,
          );

    if (error == null) return JoinLeaveOutcome.success;

    if (error is StateError) {
      switch (error.message) {
        case 'cooling-down':
          return JoinLeaveOutcome.coolingDown;
        case 'cannot-leave-while-playing':
          return JoinLeaveOutcome.cannotLeaveWhilePlaying;
      }
    }
    return joined ? JoinLeaveOutcome.leaveFailed : JoinLeaveOutcome.joinFailed;
  }
}
