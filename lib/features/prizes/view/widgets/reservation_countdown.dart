import 'dart:async';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/prize/redemption_model.dart';
import 'package:fwz/features/prizes/view/widgets/prizes_ui.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// MIN/SEC countdown for a confirmed request. Recomputed from expiresAt on
/// every tick, so it stays right after the app was backgrounded.
class ReservationCountdown extends StatefulWidget {
  final RedemptionReservationModel reservation;

  /// Fired once, when the countdown reaches zero.
  final VoidCallback onExpired;

  const ReservationCountdown({
    super.key,
    required this.reservation,
    required this.onExpired,
  });

  @override
  State<ReservationCountdown> createState() => _ReservationCountdownState();
}

class _ReservationCountdownState extends State<ReservationCountdown> {
  Timer? _ticker;
  late int _remaining;

  /// Guards against firing onExpired more than once — the callback tears
  /// down state that would otherwise be torn down repeatedly.
  bool _notified = false;

  @override
  void initState() {
    super.initState();
    _remaining = widget.reservation.remainingFrom(DateTime.now());
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void didUpdateWidget(covariant ReservationCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A reservation PUT returns a fresh expiresAt: resync the deadline
    if (oldWidget.reservation.id != widget.reservation.id ||
        oldWidget.reservation.expiresAt != widget.reservation.expiresAt) {
      _notified = false;
      _remaining = widget.reservation.remainingFrom(DateTime.now());
    }
  }

  void _tick() {
    if (!mounted) return;
    final next = widget.reservation.remainingFrom(DateTime.now());
    if (next != _remaining) setState(() => _remaining = next);

    if (next <= 0 && !_notified) {
      _notified = true;
      _ticker?.cancel();
      // Defer out of the timer callback so the parent can safely rebuild
      // or navigate in response.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onExpired();
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final minutes = _remaining ~/ 60;
    final seconds = _remaining % 60;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _TimeBox(
          value: minutes.toString().padLeft(2, '0'),
          caption: l10n.prizesCountdownMinutes,
        ),
        SizedBox(width: 12.w),
        _TimeBox(
          value: seconds.toString().padLeft(2, '0'),
          caption: l10n.prizesCountdownSeconds,
        ),
      ],
    );
  }
}

class _TimeBox extends StatelessWidget {
  final String value;
  final String caption;

  const _TimeBox({required this.value, required this.caption});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;

    return Container(
      width: 74.w,
      padding: EdgeInsets.symmetric(vertical: 11.h, horizontal: 4.w),
      decoration: BoxDecoration(
        color: p.stateHover,
        borderRadius: context.eventRadii.xl,
        border: Border.all(color: p.borderDefault),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: prizesHeadline(context, size: 26, color: p.textAccent),
          ),
          SizedBox(height: 5.h),
          Text(
            caption.toUpperCase(),
            style: context.eventText.style(EventTextKind.badge).copyWith(color: p.textTertiary),
          ),
        ],
      ),
    );
  }
}
