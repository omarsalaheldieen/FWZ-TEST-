import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Branded loading spinner: rotating tapered arcs around the FWZ logo.
class FwzSpinner extends StatefulWidget {
  final double size;
  final Color? color;

  const FwzSpinner({super.key, this.size = 38, this.color});

  @override
  State<FwzSpinner> createState() => _FwzSpinnerState();
}

class _FwzSpinnerState extends State<FwzSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color =
        widget.color ??
        context.eventColorOr(
          (p) => p.actionPrimaryBg,
          fwz: () => isDark
              ? const Color(0xFFFF0074)
              : Theme.of(context).colorScheme.primary,
        );

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (_, _) => CustomPaint(
              painter: _SpinnerArcPainter(
                rotationProgress: _controller.value,
                color: color,
              ),
              size: Size(widget.size, widget.size),
            ),
          ),
          SvgPicture.asset(
            'assets/images/fwz.svg',
            width: widget.size * 0.53,
            height: widget.size * 0.53,
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          ),
        ],
      ),
    );
  }
}

/// Two rotating tapered arcs; all geometry scales from a 38px reference so
/// small spinners keep the same proportions.
class _SpinnerArcPainter extends CustomPainter {
  final double rotationProgress;
  final Color color;

  const _SpinnerArcPainter({
    required this.rotationProgress,
    required this.color,
  });

  // Calibration: the original values at the original 38px size.
  static const double _kReferenceSize = 38;
  static const double _kReferenceInset = 4;
  static const double _kReferenceMinStroke = 1;
  static const double _kReferenceMaxStroke = 6;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / _kReferenceSize;
    final inset = _kReferenceInset * scale;
    // Floor so the radius never reaches zero on tiny sizes.
    final r = math.max(size.width / 2 - inset, size.width * 0.2);
    final tau = 2 * math.pi;

    final c = Offset(size.width / 2, size.height / 2);
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..rotate(tau * rotationProgress)
      ..translate(-c.dx, -c.dy);

    _arc(canvas, c, r, 0, tau * 0.35, scale);
    _arc(canvas, c, r, tau * 0.5, tau * 0.35, scale);

    canvas.restore();
  }

  void _arc(
    Canvas canvas,
    Offset c,
    double r,
    double start,
    double sweep,
    double scale,
  ) {
    const steps = 60;
    // Floor of 0.75 keeps the thin end visible at small sizes.
    final minStroke = math.max(_kReferenceMinStroke * scale, 0.75);
    final strokeRange = (_kReferenceMaxStroke - _kReferenceMinStroke) * scale;

    final path = Path();
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final a = start + sweep * t;
      final w = minStroke + strokeRange * t;
      final pt = Offset(
        c.dx + (r - w / 2) * math.cos(a),
        c.dy + (r - w / 2) * math.sin(a),
      );
      i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
    }
    for (int i = steps; i >= 0; i--) {
      final t = i / steps;
      final a = start + sweep * t;
      final w = minStroke + strokeRange * t;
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
  bool shouldRepaint(_SpinnerArcPainter o) =>
      o.rotationProgress != rotationProgress || o.color != color;
}
