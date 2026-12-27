import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/services/logger/app_logger.dart';
import 'package:fwz/data/models/activation/assigned_activation_model.dart';
import 'package:fwz/data/models/participation/participation_model.dart';
import 'package:fwz/data/repositories/activation_operate_repository.dart';
import 'package:material_ui/material_ui.dart';

enum OperateTab { waiting, playing }

/// Action outcome, so the view picks the message; [invalidTransition] means
/// the participant changed elsewhere (the roster is resynced).
enum OperateActionOutcome {
  success,
  callNextFailed,
  playFailed,
  resultFailed,
  cancelFailed,
  reportFailed,
  removeFailed,
  invalidTransition,
}

/// Activation Admin flow. The roster is refetched after every action (never
/// patched locally); post-action and pull refetches are silent (no shimmer).
class ActivationOperateViewModel extends ChangeNotifier {
  final ActivationOperateRepository _repo;

  ActivationOperateViewModel({ActivationOperateRepository? repository})
    : _repo = repository ?? ActivationOperateRepository.instance {
    _loadAssigned();
    // One ticker keeps every card's elapsed time live.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      notifyListeners();
    });
  }

  Timer? _ticker;

  // Assigned activations
  bool _isLoadingAssigned = true;
  bool get isLoadingAssigned => _isLoadingAssigned;

  bool _hasLoadError = false;
  bool get hasLoadError => _hasLoadError;

  List<AssignedActivationModel> _assigned = const [];
  List<AssignedActivationModel> get assigned => _assigned;

  AssignedActivationModel? _selected;
  AssignedActivationModel? get selected => _selected;

  /// True once assigned activations loaded successfully but the list is
  /// empty — distinct from [hasLoadError] (a genuine request failure).
  bool get hasNoAssignedActivations =>
      !_isLoadingAssigned && !_hasLoadError && _assigned.isEmpty;

  Future<void> _loadAssigned() async {
    _isLoadingAssigned = true;
    _hasLoadError = false;
    notifyListeners();
    try {
      _assigned = await _repo.getAssignedActivations();
      if (_assigned.length == 1) {
        _selected = _assigned.first;
        unawaited(_fetchRoster());
      }
      _isLoadingAssigned = false;
    } catch (e, st) {
      AppLogger().error(
        '[ActivationOperateViewModel] load assigned failed',
        e,
        st,
      );
      _hasLoadError = true;
      _isLoadingAssigned = false;
    }
    notifyListeners();
  }

  Future<void> retryLoadAssigned() => _loadAssigned();

  /// Picker selection; loads that activation's own roster.
  void selectActivation(AssignedActivationModel activation) {
    if (_selected?.id == activation.id) return;
    _selected = activation;
    _waiting = const [];
    _playing = const [];
    _queuedCount = 0;
    _tab = OperateTab.waiting;
    notifyListeners();
    unawaited(_fetchRoster());
  }

  // Tab
  OperateTab _tab = OperateTab.waiting;
  OperateTab get tab => _tab;

  void setTab(OperateTab tab) {
    if (_tab == tab) return;
    _tab = tab;
    notifyListeners();
  }

  // Roster (GET /activations/:id/participations)
  bool _isLoadingRoster = false;
  bool get isLoadingRoster => _isLoadingRoster;

  bool _hasRosterError = false;
  bool get hasRosterError => _hasRosterError;

  List<ParticipationModel> _waiting = const [];
  List<ParticipationModel> get waiting => _waiting;

  List<ParticipationModel> _playing = const [];
  List<ParticipationModel> get playing => _playing;

  // Slot availability: free slots (capacity at rest, counting down),
  // clamped so a stale count never goes negative
  int get waitingAreaCapacity => _selected?.waitingAreaCapacity ?? 0;
  int get playingAreaCapacity => _selected?.playingAreaCapacity ?? 0;

  int get availableWaitingSlots =>
      (waitingAreaCapacity - _waiting.length).clamp(0, waitingAreaCapacity);

  int get availablePlayingSlots =>
      (playingAreaCapacity - _playing.length).clamp(0, playingAreaCapacity);

  // What the last roster allows (capacity 0 = unknown, never blocks)
  int _queuedCount = 0;

  bool get isQueueEmpty => _queuedCount <= 0;

  bool get isWaitingAreaFull =>
      waitingAreaCapacity > 0 && _waiting.length >= waitingAreaCapacity;

  bool get isPlayingAreaFull =>
      playingAreaCapacity > 0 && _playing.length >= playingAreaCapacity;

  /// Call next can work: someone in line and a free waiting slot.
  bool get canCallNext => !isQueueEmpty && !isWaitingAreaFull;

  /// Play can work: a free playing slot.
  bool get canPlay => !isPlayingAreaFull;

  /// Why call next can't work on the current roster, as the server's error.
  AppError? _callNextBlocker() {
    if (isQueueEmpty) {
      return AppError(code: AppErrorCode.participationQueueEmpty);
    }
    if (isWaitingAreaFull) {
      return AppError(
        code: AppErrorCode.participationWaitingAreaFull,
        details: {
          'occupancy': _waiting.length,
          'capacity': waitingAreaCapacity,
        },
      );
    }
    return null;
  }

  Future<void> _fetchRoster({bool silent = false}) async {
    final activation = _selected;
    if (activation == null) return;
    if (!silent) {
      _isLoadingRoster = true;
      _hasRosterError = false;
      notifyListeners();
    }
    try {
      final roster = await _repo.getParticipations(activation.id);
      _waiting = roster.items
          .where((p) => p.status == ParticipationStatus.waitingArea)
          .toList();
      _playing = roster.items
          .where((p) => p.status == ParticipationStatus.playing)
          .toList();
      _queuedCount = roster.queuedCount;
      if (!silent) _hasRosterError = false;
    } catch (e, st) {
      AppLogger().error(
        '[ActivationOperateViewModel] fetch roster failed',
        e,
        st,
      );
      // A failed silent refetch keeps the last-known list.
      if (!silent) _hasRosterError = true;
    } finally {
      if (!silent) _isLoadingRoster = false;
      notifyListeners();
    }
  }

  /// "Try again" on the roster error state (visible: shows the shimmer).
  Future<void> retryLoadRoster() => _fetchRoster();

  /// Pull-to-refresh: silent, the gesture's indicator shows the loading.
  Future<void> refreshRoster() => _fetchRoster(silent: true);

  final Set<String> _actingParticipationIds = {};
  bool isActingOn(String participationId) =>
      _actingParticipationIds.contains(participationId);

  bool _isCallingNext = false;
  bool get isCallingNext => _isCallingNext;

  /// Typed error from the last callNext() failure (the page branches on its
  /// code/details); null on success or a non-API failure.
  AppError? lastCallNextError;

  /// Typed error from the last [_runAction] failure; reset at the start of
  /// each action so a stale error never leaks into the next one.
  AppError? lastActionError;

  /// Elapsed time since [from] as "0m 00s"; re-read on every tick.
  String elapsedSince(DateTime? from) {
    if (from == null) return '0m 00s';
    final elapsed = DateTime.now().difference(from);
    final minutes = elapsed.inMinutes.clamp(0, 99);
    final seconds = elapsed.inSeconds.remainder(60).clamp(0, 59);
    return '${minutes}m ${seconds.toString().padLeft(2, '0')}s';
  }

  /// Extracts the typed AppError from a caught exception, or null if it
  /// wasn't a structured API error (network/parse failure).
  AppError? _extractAppError(Object e) =>
      (e is DioException && e.error is AppError) ? e.error as AppError : null;

  /// POST /activations/:id/participations/next, then a silent roster
  /// refetch (the card has its own loading state).
  Future<OperateActionOutcome> callNext() async {
    final activation = _selected;
    if (activation == null || _isCallingNext) {
      return OperateActionOutcome.success;
    }
    _isCallingNext = true;
    lastCallNextError = null;
    notifyListeners();
    try {
      // Blocked on the last roster (no live updates here): recheck first,
      // and only call when it can work now.
      if (!canCallNext) {
        await _fetchRoster(silent: true);
        final blocker = _callNextBlocker();
        if (blocker != null) {
          lastCallNextError = blocker;
          return OperateActionOutcome.callNextFailed;
        }
      }
      await _repo.callNext(activation.id);
      await _fetchRoster(silent: true);
      return OperateActionOutcome.success;
    } catch (e, st) {
      AppLogger().error('[ActivationOperateViewModel] callNext failed', e, st);
      lastCallNextError = _extractAppError(e);
      // The roster was out of date: refresh so the button shows the truth.
      final code = lastCallNextError?.code;
      if (code == AppErrorCode.participationQueueEmpty ||
          code == AppErrorCode.participationWaitingAreaFull) {
        await _fetchRoster(silent: true);
      }
      return OperateActionOutcome.callNextFailed;
    } finally {
      _isCallingNext = false;
      notifyListeners();
    }
  }

  /// Runs [action] with the shared acting state, a silent roster refetch on
  /// success or an invalid transition, and outcome mapping.
  Future<OperateActionOutcome> _runAction(
    ParticipationModel participation,
    Future<void> Function() action,
    OperateActionOutcome failureOutcome,
  ) async {
    if (_actingParticipationIds.contains(participation.id)) {
      return OperateActionOutcome.success;
    }
    _actingParticipationIds.add(participation.id);
    lastActionError = null;
    notifyListeners();
    try {
      await action();
      await _fetchRoster(silent: true);
      return OperateActionOutcome.success;
    } catch (e, st) {
      AppLogger().error('[ActivationOperateViewModel] action failed', e, st);
      final appError = _extractAppError(e);
      lastActionError = appError;
      final isStale =
          appError?.code == AppErrorCode.participationInvalidTransition;
      // Out-of-date roster: refresh so the buttons show the truth.
      if (isStale ||
          appError?.code == AppErrorCode.participationPlayingAreaFull) {
        await _fetchRoster(silent: true);
      }
      return isStale ? OperateActionOutcome.invalidTransition : failureOutcome;
    } finally {
      _actingParticipationIds.remove(participation.id);
      notifyListeners();
    }
  }

  /// POST /participations/:id/play. With the playing area full on the last
  /// roster, rechecks first and only plays when a slot is free now.
  Future<OperateActionOutcome> markPlaying(
    ParticipationModel participation,
  ) async {
    if (isPlayingAreaFull) {
      if (_actingParticipationIds.contains(participation.id)) {
        return OperateActionOutcome.success;
      }
      _actingParticipationIds.add(participation.id);
      lastActionError = null;
      notifyListeners();
      await _fetchRoster(silent: true);
      _actingParticipationIds.remove(participation.id);
      notifyListeners();
      if (isPlayingAreaFull) {
        lastActionError = AppError(
          code: AppErrorCode.participationPlayingAreaFull,
          details: {
            'occupancy': _playing.length,
            'capacity': playingAreaCapacity,
          },
        );
        return OperateActionOutcome.playFailed;
      }
    }
    return _runAction(
      participation,
      () => _repo.markPlaying(participation.id),
      OperateActionOutcome.playFailed,
    );
  }

  /// POST /participations/:id/result. [result] is one of
  /// ParticipationResult's constants.
  Future<OperateActionOutcome> submitResult(
    ParticipationModel participation,
    String result,
  ) {
    return _runAction(
      participation,
      () => _repo.submitResult(participation.id, result),
      OperateActionOutcome.resultFailed,
    );
  }

  /// POST /participations/:id/cancel.
  Future<OperateActionOutcome> cancel(ParticipationModel participation) {
    return _runAction(
      participation,
      () => _repo.cancel(participation.id),
      OperateActionOutcome.cancelFailed,
    );
  }

  /// POST /participations/:id/report. [reason] is one of
  /// ParticipationReportReason's constants; [details] may be empty.
  Future<OperateActionOutcome> report(
    ParticipationModel participation, {
    required String reason,
    String details = '',
  }) {
    return _runAction(
      participation,
      () => _repo.report(participation.id, reason: reason, details: details),
      OperateActionOutcome.reportFailed,
    );
  }

  /// POST /participations/:id/remove.
  Future<OperateActionOutcome> remove(ParticipationModel participation) {
    return _runAction(
      participation,
      () => _repo.remove(participation.id),
      OperateActionOutcome.removeFailed,
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
