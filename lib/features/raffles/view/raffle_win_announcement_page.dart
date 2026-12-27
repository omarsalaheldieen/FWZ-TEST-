import 'dart:async';

import 'package:fwz/core/app/providers/settings_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/data/models/raffle/raffle_drawn_event.dart';
import 'package:fwz/features/raffles/view/widgets/raffle_win_flicker_body.dart';
import 'package:fwz/features/raffles/view/widgets/raffle_win_static_body.dart';
import 'package:material_ui/material_ui.dart';

/// Color swap rate: fast enough to read as a strobe an operator can spot
/// in the crowd.
const _flickerInterval = Duration(milliseconds: 250);

/// Full-screen raffle.drawn takeover: a colour strobe for the server's
/// duration, or the static "You Won!" screen.
class RaffleWinAnnouncementPage extends StatefulWidget {
  final RaffleDrawnEvent event;

  const RaffleWinAnnouncementPage({super.key, required this.event});

  @override
  State<RaffleWinAnnouncementPage> createState() =>
      _RaffleWinAnnouncementPageState();
}

class _RaffleWinAnnouncementPageState extends State<RaffleWinAnnouncementPage> {
  Timer? _flickerTimer;
  Timer? _flickerStopTimer;
  bool _showPrimary = true;

  bool get _hasFlicker => widget.event.hasFlicker;

  /// Total strobe time before the page closes itself (a server setting with
  /// a 60s fallback).
  Duration get _flickerDuration =>
      Duration(seconds: SettingsProvider.instance.raffleFlickerDurationSeconds);

  Color get _primaryFlickerColor =>
      widget.event.flickerColorPrimary ?? context.eventMediaColors.actionPrimaryBg;

  Color get _secondaryFlickerColor =>
      widget.event.flickerColorSecondary ?? context.eventMediaColors.bgSurfaceSunken;

  @override
  void initState() {
    super.initState();
    if (_hasFlicker) {
      _flickerTimer = Timer.periodic(_flickerInterval, (_) {
        if (!mounted) return;
        setState(() => _showPrimary = !_showPrimary);
      });
      // Close the page when the strobe ends (stop the swaps first)
      _flickerStopTimer = Timer(_flickerDuration, () {
        if (!mounted) return;
        _flickerTimer?.cancel();
        Navigator.of(context).maybePop();
      });
    }
  }

  @override
  void dispose() {
    _flickerTimer?.cancel();
    _flickerStopTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      child: Scaffold(
        backgroundColor: _hasFlicker
            ? (_showPrimary ? _primaryFlickerColor : _secondaryFlickerColor)
            : context.eventColors.bgCanvas,
        body: _hasFlicker
            ? RaffleWinFlickerBody(event: widget.event)
            : RaffleWinStaticBody(event: widget.event),
      ),
    );
  }
}
