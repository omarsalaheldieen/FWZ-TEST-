import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Branded pull-to-refresh that slides the content down. Never use
/// BouncingScrollPhysics inside (it double-moves the content on iOS).
class FwzRefreshWrapper extends StatefulWidget {
  /// The scroll view to wrap.
  /// Must use ClampingScrollPhysics(parent: AlwaysScrollableScrollPhysics()).
  final Widget child;

  /// Called when the user pulls past the trigger threshold and releases.
  /// The spinner keeps spinning until this future resolves.
  final Future<void> Function() onRefresh;

  /// How far (px) the user must overscroll to trigger a refresh.
  final double triggerDistance;

  /// Height (px) of the stable slot shown while the refresh is running.
  final double indicatorHeight;

  /// Rubber-band resistance: 0.4 moves the content 4 px per 10 px of drag.
  final double resistance;

  /// Diameter (px) of the FWZ pull indicator.
  final double indicatorSize;

  /// Arc/logo colour override. Defaults to the theme's primary action colour.
  final Color? color;

  const FwzRefreshWrapper({
    super.key,
    required this.child,
    required this.onRefresh,
    this.triggerDistance = 120,
    this.indicatorHeight = 68,
    this.resistance = 0.4,
    this.indicatorSize = 44,
    this.color,
  });

  @override
  State<FwzRefreshWrapper> createState() => _FwzRefreshWrapperState();
}

class _FwzRefreshWrapperState extends State<FwzRefreshWrapper>
    with TickerProviderStateMixin {
  // Raw pixel offset — unbounded, can exceed triggerDistance during drag.
  late final AnimationController _offsetAnim = AnimationController.unbounded(
    vsync: this,
    value: 0,
  );

  // Drives arc rotation (0→1 = one full turn) while refresh is running.
  late final AnimationController _spinAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  double _dragOffset = 0;
  bool _isTriggered = false;

  @override
  void dispose() {
    _offsetAnim.dispose();
    _spinAnim.dispose();
    super.dispose();
  }

  // Handles pull (overscroll), mid-drag reversal and release; returns
  // false so notifications keep bubbling.
  bool _onNotification(ScrollNotification n) {
    // Only the direct child (depth 0): nested scrollers like the sponsor
    // marquee would otherwise drain _dragOffset mid-pull.
    if (n.depth != 0) return false;

    // Ignore all notifications while a refresh is already running.
    if (_isTriggered) return false;

    // 1. Pulling past the top edge (overscroll < 0)
    if (n is OverscrollNotification && n.overscroll < 0) {
      _dragOffset = (_dragOffset + (-n.overscroll * widget.resistance)).clamp(
        0.0,
        widget.triggerDistance * 1.8,
      );
      _offsetAnim.value = _dragOffset;
      return false;
    }

    // 2. Finger reversing upward (scrollDelta > 0)
    if (n is ScrollUpdateNotification && _dragOffset > 0) {
      final d = n.scrollDelta ?? 0;
      if (d > 0) {
        _dragOffset = (_dragOffset - d / widget.resistance).clamp(
          0.0,
          double.infinity,
        );
        _offsetAnim.value = _dragOffset;
      }
    }

    // 3. Finger lifted: trigger or snap back
    if (n is ScrollEndNotification && _dragOffset > 0) {
      _dragOffset >= widget.triggerDistance ? _trigger() : _snapBack();
    }

    return false;
  }

  // Trigger (threshold reached)
  Future<void> _trigger() async {
    setState(() => _isTriggered = true);
    _spinAnim.repeat();

    // Snap content to the stable indicator slot.
    await _offsetAnim.animateTo(
      widget.indicatorHeight,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
    );

    // Run the caller's async refresh work.
    await widget.onRefresh();

    if (!mounted) return;
    _spinAnim.stop();

    // Slide everything back to zero.
    await _offsetAnim.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );

    setState(() {
      _isTriggered = false;
      _dragOffset = 0;
    });
  }

  // Snap back (threshold not reached)
  void _snapBack() {
    _dragOffset = 0;
    _offsetAnim.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => Theme.of(context).colorScheme.primary);
    // Space under the indicator; centres it in the slot while refreshing.
    final bottomGap = (widget.indicatorHeight - widget.indicatorSize) / 2;

    return NotificationListener<ScrollNotification>(
      onNotification: _onNotification,
      // The pulled content never paints past this widget's edges (over the
      // top bar above it or a footer below it).
      child: ClipRect(
        child: AnimatedBuilder(
          // Merging both controllers into one listener means a single
          // rebuild path — no duplicate frame work.
          animation: Listenable.merge([_offsetAnim, _spinAnim]),
          builder: (context, child) {
            final offset = _offsetAnim.value;
            final pullProgress = (offset / widget.triggerDistance).clamp(
              0.0,
              1.0,
            );

            return Stack(
              children: [
                // Scroll content slides down as the user pulls.
                Transform.translate(offset: Offset(0, offset), child: child),

                // Indicator in the revealed gap, anchored to its bottom and
                // clipped to it: it slides out from the top edge and never
                // covers the content.
                if (offset > 0)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: offset,
                    child: Stack(
                      clipBehavior: Clip.hardEdge,
                      children: [
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: bottomGap,
                          child: Center(
                            child: Opacity(
                              // Fades in over the first third of the pull.
                              opacity: _isTriggered
                                  ? 1.0
                                  : (pullProgress * 3).clamp(0.0, 1.0),
                              child: _FwzPullIndicator(
                                pullProgress: pullProgress,
                                // null = drag mode (arcs grow/shrink)
                                // non-null = spinning mode (arcs rotate)
                                rotationProgress: _isTriggered
                                    ? _spinAnim.value
                                    : null,
                                size: widget.indicatorSize,
                                color: color,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
          // Passing child through keeps the scroll subtree from rebuilding
          // on every animation frame.
          child: widget.child,
        ),
      ),
    );
  }
}

/// Pull indicator: arcs grow with the pull (logo fades in over the first
/// half), then rotate while refreshing.
class _FwzPullIndicator extends StatelessWidget {
  final double pullProgress; // 0.0–1.0
  final double? rotationProgress; // 0.0–1.0, null = drag mode
  final double size;
  final Color color;

  const _FwzPullIndicator({
    required this.pullProgress,
    required this.size,
    required this.color,
    this.rotationProgress,
  });

  @override
  Widget build(BuildContext context) {
    final spinning = rotationProgress != null;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: spinning
                ? _RotatingArcPainter(
                    rotationProgress: rotationProgress!,
                    color: color,
                  )
                : _GrowingArcPainter(fillProgress: pullProgress, color: color),
          ),
          Opacity(
            opacity: spinning ? 1.0 : (pullProgress * 2).clamp(0.0, 1.0),
            child: SvgPicture.asset(
              'assets/images/fwz.svg',
              width: size * 0.50,
              height: size * 0.50,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
          ),
        ],
      ),
    );
  }
}

/// Full tapered arcs rotating while the refresh runs.
class _RotatingArcPainter extends CustomPainter {
  final double rotationProgress; // 0.0–1.0
  final Color color;

  const _RotatingArcPainter({
    required this.rotationProgress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 4;
    final tau = 2 * math.pi;
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..rotate(tau * rotationProgress)
      ..translate(-c.dx, -c.dy);
    _arc(canvas, c, r, 0, tau * 0.35);
    _arc(canvas, c, r, tau * 0.5, tau * 0.35);
    canvas.restore();
  }

  void _arc(Canvas canvas, Offset c, double r, double start, double sweep) {
    const steps = 60;
    final path = Path();
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final a = start + sweep * t;
      final w = 1 + 5 * t;
      final pt = Offset(
        c.dx + (r - w / 2) * math.cos(a),
        c.dy + (r - w / 2) * math.sin(a),
      );
      i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
    }
    for (int i = steps; i >= 0; i--) {
      final t = i / steps;
      final a = start + sweep * t;
      final w = 1 + 5 * t;
      path.lineTo(
        c.dx + (r + w / 2) * math.cos(a),
        c.dy + (r + w / 2) * math.sin(a),
      );
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(_RotatingArcPainter o) =>
      o.rotationProgress != rotationProgress || o.color != color;
}

/// Tapered arcs that grow with [fillProgress], drawn thick end first so the
/// thin tip retracts first when the pull reverses.
class _GrowingArcPainter extends CustomPainter {
  final double fillProgress; // 0.0–1.0
  final Color color;

  const _GrowingArcPainter({required this.fillProgress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (fillProgress <= 0) return;
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 4;
    final tau = 2 * math.pi;
    final sweep = tau * 0.35;
    _partial(canvas, c, r, 0, sweep);
    _partial(canvas, c, r, tau * 0.5, sweep);
  }

  void _partial(Canvas canvas, Offset c, double r, double start, double sweep) {
    const steps = 60;
    // drawSteps decreasing → thin tip retracts (thick end stays anchored)
    final drawSteps = (steps * fillProgress).round().clamp(1, steps);
    final path = Path();

    // Outer edge — thick end first (t = 1.0 down to 0)
    for (int i = 0; i <= drawSteps; i++) {
      final t = 1.0 - i / steps;
      final a = start + sweep * t;
      final w = 1 + 5 * t;
      final pt = Offset(
        c.dx + (r - w / 2) * math.cos(a),
        c.dy + (r - w / 2) * math.sin(a),
      );
      i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
    }
    // Inner edge — reverse direction
    for (int i = drawSteps; i >= 0; i--) {
      final t = 1.0 - i / steps;
      final a = start + sweep * t;
      final w = 1 + 5 * t;
      path.lineTo(
        c.dx + (r + w / 2) * math.cos(a),
        c.dy + (r + w / 2) * math.sin(a),
      );
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(_GrowingArcPainter o) =>
      o.fillProgress != fillProgress || o.color != color;
}
