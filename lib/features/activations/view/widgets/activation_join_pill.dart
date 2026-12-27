import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/fwz_spinner.dart';
import 'package:fwz/common/sheets/action_error_sheet.dart';
import 'package:fwz/core/app/providers/participation_provider.dart';
import 'package:fwz/core/app/providers/settings_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/errors/app_error.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/errors/app_error_mapper.dart';
import 'package:fwz/core/routing/auth_gate.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/activation/activation_model.dart';
import 'package:fwz/data/models/participation/participation_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Shared activation Join/Leave CTA: Join, Leave, Playing, cooldown or a
/// spinner. Owns its tap so the parent card's onTap doesn't also fire.
class ActivationJoinPill extends StatefulWidget {
  final ActivationModel activation;

  /// Visual size. `compact` = card pills (grid/hero); `expanded` = the
  /// full-width sheet footer button.
  final ActivationJoinPillSize size;

  /// When true, render ONLY the state icon in a compact circle (no text) —
  /// used by the Home discovery card. Ignores [size].
  final bool iconOnly;

  const ActivationJoinPill({
    super.key,
    required this.activation,
    this.size = ActivationJoinPillSize.compact,
    this.iconOnly = false,
  });

  @override
  State<ActivationJoinPill> createState() => _ActivationJoinPillState();
}

enum ActivationJoinPillSize { compact, expanded, hero }

/// The participation state one pill shows.
typedef _PillState = ({
  bool joined,
  DateTime? cooldownUntil,
  bool acting,
  String? status,
  bool atQueueLimit,
});

class _ActivationJoinPillState extends State<ActivationJoinPill> {
  Timer? _ticker;

  // Also runs when this pill's selected participation state changes.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  // A parent rebuild can skip didChangeDependencies; sync here too.
  @override
  void didUpdateWidget(covariant ActivationJoinPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTicker();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  /// Re-renders the countdown each second while this activation cools down.
  void _syncTicker() {
    final participation = context.read<ParticipationProvider>();
    final cooling = participation.isCoolingDown(widget.activation.id);
    if (cooling && _ticker == null) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {});
        _syncTicker();
      });
    } else if (!cooling && _ticker != null) {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  static _PillState _stateOf(ParticipationProvider p, String id) => (
    joined: p.isActiveFor(id),
    cooldownUntil: p.cooldownUntilFor(id),
    acting: p.isActingFor(id),
    status: p.activeFor(id)?.status,
    atQueueLimit: p.isAtQueueLimit,
  );

  String _fmt(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  // The structured AppError of a join()/leave() failure, if any.
  AppError? _appErrorOf(Object error) =>
      (error is DioException && error.error is AppError)
      ? error.error as AppError
      : null;

  Future<void> _showMaxQueuesSheet(String max) {
    final l10n = AppLocalizations.of(context)!;
    return showActionErrorSheet(
      context,
      icon: PhosphorIconsBold.usersFour,
      title: l10n.activationsMaxQueuesTitle,
      subtitle: l10n.activationsMaxQueuesMessage(max),
    );
  }

  Future<void> _onTap(ParticipationProvider participation) async {
    // Browsing is public; joining needs an account.
    if (!AuthGate.ensure(context)) return;
    final joined = participation.isActiveFor(widget.activation.id);
    final l10n = AppLocalizations.of(context)!;

    if (joined) {
      final error = await participation.leave(widget.activation.id);
      if (!mounted || error == null) return;

      // Race guard: the button is already hidden while PLAYING.
      if (error is StateError &&
          error.message == 'cannot-leave-while-playing') {
        await showActionErrorSheet(
          context,
          title: l10n.activationsActionErrorTitle,
          subtitle: l10n.activationsCannotLeavePlaying,
        );
        return;
      }

      // Other leave failures: mapped server message or generic copy.
      final appError = _appErrorOf(error);
      await showActionErrorSheet(
        context,
        title: l10n.activationsActionErrorTitle,
        subtitle: appError != null
            ? AppErrorMapper.map(appError, context)
            : l10n.activationsLeaveFailed,
      );
      return;
    }

    // Queue limit reached: explain instead of calling the API.
    if (participation.isAtQueueLimit) {
      await _showMaxQueuesSheet('${participation.maxActiveQueues ?? ''}');
      return;
    }

    final error = await participation.join(
      widget.activation.id,
      activationName: widget.activation.name,
      activationThumbnail: widget.activation.displayImage,
    );
    if (!mounted || error == null) return;

    // Race guard: the button is already disabled during cooldown.
    if (error is StateError && error.message == 'cooling-down') {
      await showActionErrorSheet(
        context,
        title: l10n.activationsActionErrorTitle,
        subtitle: l10n.activationsCooldownActive,
      );
      return;
    }

    // Race guard: the limit was reached while this tap was waiting.
    if (error is StateError && error.message == 'max-queues-reached') {
      await _showMaxQueuesSheet('${participation.maxActiveQueues ?? ''}');
      return;
    }

    final appError = _appErrorOf(error);
    if (appError?.code == AppErrorCode.participationMaxQueuesReached) {
      await _showMaxQueuesSheet(appError?.details?['max']?.toString() ?? '');
      return;
    }

    // Other join failures: mapped server message or generic copy.
    await showActionErrorSheet(
      context,
      title: l10n.activationsActionErrorTitle,
      subtitle: appError != null
          ? AppErrorMapper.map(appError, context)
          : l10n.activationsJoinFailed,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final primary = context.eventColors.actionPrimaryBg;
    final text = MediaColors.text;

    // Only this activation's state rebuilds the pill, not every queue update.
    final id = widget.activation.id;
    // Rebuild when the event's queue max setting arrives or changes.
    context.select<SettingsProvider, int?>((s) => s.maxActivePerUser);
    final slice = context.select<ParticipationProvider, _PillState>(
      (p) => _stateOf(p, id),
    );
    final joinedHere = slice.joined;
    final cooldownUntil = slice.cooldownUntil;
    final coolingDown =
        cooldownUntil != null && cooldownUntil.isAfter(DateTime.now());
    final acting = slice.acting;

    final status = slice.status;
    final isPlaying = joinedHere && status == ParticipationStatus.playing;
    final isLeaveStyle = joinedHere && !isPlaying && !coolingDown;
    // Full in other queues: Join here is shown disabled
    final limitReached = !joinedHere && !coolingDown && slice.atQueueLimit;

    String label;
    IconData? icon;
    Color bg;
    Color fg;
    Color? border;

    if (coolingDown) {
      // Cooldown: Leave-style fill with hint-coloured text; the icon circle
      // keeps the transparent outlined look.
      label = _fmt(cooldownUntil.difference(DateTime.now()));
      icon = PhosphorIconsFill.hourglass;
      if (!widget.iconOnly) {
        bg = context.eventColors.bgSurfaceRaised;
        fg = context.eventColors.textSecondary;
        border = null;
      } else {
        bg = Colors.transparent;
        fg = text;
        border = primary;
      }
    } else if (isPlaying) {
      // Playing: My Queues' "Playing" status colours (theme-aware).
      label = l10n.activationsStatusPlaying;
      icon = PhosphorIconsFill.gameController;
      bg = context.eventColors.statusInfoBg;
      border = context.eventColors.statusInfoBorder;
      fg = context.eventColors.statusInfoFg;
    } else if (joinedHere) {
      // In queue → Leave (My Queues' filled Leave recipe)
      label = l10n.activationsLeaveButton;
      icon = PhosphorIconsBold.signOut;
      bg = Colors.transparent;
      fg = context.eventColors.textPrimary;
      border = context.eventColors.actionPrimaryBg;
    } else if (limitReached) {
      // Queue limit reached: disabled Join (tap explains why)
      label = l10n.activationsJoinButton;
      icon = PhosphorIconsBold.signIn;
      bg = context.eventColors.actionDisabledBg;
      fg = context.eventColors.textDisabled;
      border = context.eventColors.borderSubtle;
    } else {
      // Not joined → "Join", filled primary. Icon (signIn) is used only in
      // icon-only mode; the text pill omits it.
      label = l10n.activationsJoinButton;
      icon = PhosphorIconsBold.signIn;
      bg = primary;
      fg = context.eventColors.textOnPrimary;
      border = null;
    }

    final tappable = !isPlaying && !coolingDown && !acting;

    // Icon-only variant (Home discovery card): 24px circle
    if (widget.iconOnly) {
      final circle = Container(
        width: 24.r,
        height: 24.r,
        decoration: BoxDecoration(
          borderRadius: context.eventRadii.full,
          color: bg,
          border: border != null
              ? Border.all(color: border, width: 1.5.w)
              : null,
        ),
        child: Center(
          child: acting
              ? FwzSpinner(size: 14.r, color: fg)
              : PhosphorIcon(icon, size: 13.r, color: fg),
        ),
      );
      if (!tappable) return circle;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _onTap(context.read<ParticipationProvider>()),
        child: circle,
      );
    }

    final expanded = widget.size == ActivationJoinPillSize.expanded;
    final hero = widget.size == ActivationJoinPillSize.hero;

    // Sizing per surface (hero keeps the original hero-card size)
    final hPad = expanded
        ? 20.w
        : hero
        ? 48.w
        : 10.w;
    final vPad = expanded || hero ? (hero ? 8.h : 14.h) : 6.h;
    final radius = context.eventRadii.value(EventRadiusToken.md);
    final spinnerSize = expanded ? 22.r : (hero ? 20.r : 16.r);

    Widget content = acting
        ? SizedBox(
            height: spinnerSize,
            width: spinnerSize,
            child: Center(
              child: FwzSpinner(size: spinnerSize, color: fg),
            ),
          )
        : Row(
            mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Flexible lets the label ellipsize when the pill is squeezed.
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.eventText
                      .style(
                        expanded || hero
                            ? EventTextKind.labelLg
                            : EventTextKind.labelMd,
                      )
                      .copyWith(color: fg),
                ),
              ),
            ],
          );

    final pill = Container(
      width: expanded ? double.infinity : null,
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
        border: border != null ? Border.all(color: border, width: 1.5.w) : null,
      ),
      child: content,
    );

    if (!tappable) return pill;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onTap(context.read<ParticipationProvider>()),
      child: pill,
    );
  }
}
