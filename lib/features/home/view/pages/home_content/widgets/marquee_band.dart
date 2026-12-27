import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/text/mixed_script_text.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:material_ui/material_ui.dart';

/// Full-width auto-scrolling band of text [labels] or widget [items]; used by
/// Featured Games and the sponsor bands.
class MarqueeBand extends StatefulWidget {
  /// Text-mode content; ignored when [items] is provided.
  final List<String> labels;

  /// Required alongside [labels] in text mode; unused in [items] mode.
  final Color? textColor;

  /// Widget-mode content (e.g. game logos); wins over [labels] when non-empty.
  final List<Widget>? items;

  final Color backgroundColor;

  /// Scrolls the other way (the second sponsor band).
  final bool reverse;

  /// Whole-ribbon tilt in degrees (0 = horizontal).
  final double rotationDegrees;

  /// Height of the content row, excluding vertical padding.
  final double contentHeight;

  /// Vertical padding above/below the content row.
  final double verticalPadding;

  /// Horizontal padding on either side of each item.
  final double itemHorizontalPadding;

  const MarqueeBand({
    super.key,
    this.labels = const [],
    this.textColor,
    this.items,
    required this.backgroundColor,
    this.reverse = false,
    this.rotationDegrees = 0,
    double? contentHeight,
    double? verticalPadding,
    double? itemHorizontalPadding,
  }) : contentHeight = contentHeight ?? 20,
       verticalPadding = verticalPadding ?? 8,
       itemHorizontalPadding = itemHorizontalPadding ?? 20,
       assert(
         items != null || textColor != null,
         'MarqueeBand needs either `items` or `labels`+`textColor`.',
       );

  @override
  State<MarqueeBand> createState() => _MarqueeBandState();
}

class _MarqueeBandState extends State<MarqueeBand>
    with SingleTickerProviderStateMixin {
  late final ScrollController _controller;
  Ticker? _ticker;
  Duration _lastTick = Duration.zero;

  static const double _pixelsPerSecond = 30.0;

  /// Longest step per tick, so a resumed ticker doesn't jump the band.
  static const Duration _maxStep = Duration(milliseconds: 50);

  /// Short lists are repeated up to this count before the 3x copy, so the loop
  /// always has enough scroll width.
  static const int _minItems = 10;

  late List<Widget> _display;

  @override
  void initState() {
    super.initState();
    _controller = ScrollController();
    _display = _buildDisplay();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _lastTick = Duration.zero;
      _ticker = createTicker(_onTick)..start();
    });
  }

  @override
  void didUpdateWidget(covariant MarqueeBand oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Rebuild on every update (e.g. theme-swapped logos); setState repaints.
    setState(() {
      _display = _buildDisplay();
    });
  }

  /// Pads the current items to [_minItems], then copies them three times.
  List<Widget> _buildDisplay() {
    final source = (widget.items != null && widget.items!.isNotEmpty)
        ? widget.items!
        : widget.labels
              .map<Widget>(
                (l) => Builder(
                  builder: (context) => MixedScriptText(
                    l,
                    // Per-run fonts: API sponsor names can be Arabic
                    // in any UI language.
                    style: context.eventText.style(EventTextKind.labelLg).copyWith(color: widget.textColor),
                  ),
                ),
              )
              .toList();

    final padded = <Widget>[];
    if (source.isNotEmpty) {
      while (padded.length < _minItems) {
        padded.addAll(source);
      }
    }
    return [...padded, ...padded, ...padded];
  }

  void _onTick(Duration elapsed) {
    if (!_controller.hasClients) {
      _lastTick = elapsed;
      return;
    }
    final gap = _lastTick == Duration.zero
        ? Duration.zero
        : elapsed - _lastTick;
    _lastTick = elapsed;
    if (gap == Duration.zero) return;
    // A muted ticker (hidden tab, covered route) resumes with a long gap.
    final dt = gap > _maxStep ? _maxStep : gap;

    // One copy's width = a third of the full scroll extent (3x copies).
    final loopWidth =
        (_controller.position.maxScrollExtent +
            _controller.position.viewportDimension) /
        3;
    if (loopWidth <= 0) return;

    final delta = _pixelsPerSecond * dt.inMicroseconds / 1000000.0;
    final current = _controller.offset;

    if (current >= loopWidth * 2) {
      _controller.jumpTo(current - loopWidth);
    } else {
      _controller.jumpTo(current + delta);
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final band = Container(
      width: double.infinity,
      color: widget.backgroundColor,
      padding: EdgeInsets.symmetric(vertical: widget.verticalPadding.h),
      child: SizedBox(
        height: widget.contentHeight.h,
        // Eager, not a lazy list: the loop needs the exact content width.
        child: SingleChildScrollView(
          controller: _controller,
          reverse: widget.reverse,
          scrollDirection: Axis.horizontal,
          // Not user-scrollable, so it can't steal pull-to-refresh.
          physics: const NeverScrollableScrollPhysics(),
          child: Row(
            children: [
              for (final item in _display)
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.itemHorizontalPadding.w,
                  ),
                  child: Center(child: item),
                ),
            ],
          ),
        ),
      ),
    );

    if (widget.rotationDegrees == 0) return band;

    // Shallow tilt; the slight overflow bleeds into the section spacing.
    return Transform.rotate(
      angle: widget.rotationDegrees * math.pi / 180,
      child: band,
    );
  }
}
