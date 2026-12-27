import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/fwz_spinner.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Shared QR viewfinder: hint, camera in a rounded square with accent
/// corner brackets and a scan line, and a status pill.
class QrScannerViewfinder extends StatefulWidget {
  final MobileScannerController controller;
  final void Function(BarcodeCapture) onDetect;
  final String hint;

  /// Shows a spinner overlay while the caller handles a detected code.
  final bool isProcessing;

  /// The "Looking for a QR code…" pill; off where the page shows its own
  /// status line.
  final bool showStatus;

  const QrScannerViewfinder({
    super.key,
    required this.controller,
    required this.onDetect,
    required this.hint,
    this.isProcessing = false,
    this.showStatus = true,
  });

  @override
  State<QrScannerViewfinder> createState() => _QrScannerViewfinderState();
}

class _QrScannerViewfinderState extends State<QrScannerViewfinder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep;

  /// Design box size.
  static const double _designBox = 260;

  /// Vertical room for the hint, the pill and the gaps around the box.
  static const double _chrome = 130;

  @override
  void initState() {
    super.initState();
    _sweep = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        // 260 on a phone; smaller when the screen leaves less room
        final maxW = constraints.maxWidth.isFinite
            ? constraints.maxWidth - 48.w
            : _designBox.r;
        final maxH = constraints.maxHeight.isFinite
            ? constraints.maxHeight - _chrome.h
            : _designBox.r;
        final box = math.max(
          160.0,
          math.min(_designBox.r, math.min(maxW, maxH)),
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Text(
                widget.hint,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.eventText
                    .or(
                      EventTextKind.labelMd,
                      fwz: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: context.eventColorOr(
                          (p) => p.textSecondary,
                          fwz: () => colors.inkMuted,
                        ),
                      ),
                    )
                    ?.copyWith(
                      color: context.eventColorOr(
                        (p) => p.textSecondary,
                        fwz: () => colors.inkMuted,
                      ),
                    ),
              ),
            ),
            SizedBox(height: 24.h),
            SizedBox(
              width: box,
              height: box,
              child: Stack(
                children: [
                  // Camera cropped to the rounded square
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: context.eventRadii.or(
                        EventRadiusToken.xxxl,
                        fwz: 32,
                      ),
                      child: ColoredBox(
                        color: context.eventColorOr(
                          (p) => p.bgSurfaceRaised,
                          fwz: () => colors.surfaceRaised,
                        ),
                        child: MobileScanner(
                          controller: widget.controller,
                          onDetect: widget.onDetect,
                        ),
                      ),
                    ),
                  ),

                  // Corner brackets on the box edge
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _CornerBracketsPainter(
                        color: context.eventColorOr(
                          (p) => p.actionPrimaryBg,
                          fwz: () => colors.accent,
                        ),
                        radius: 24.r,
                        length: box * (60 / _designBox),
                        stroke: 4.r,
                      ),
                    ),
                  ),

                  // Sweeping scan line, inside the bracket area
                  AnimatedBuilder(
                    animation: _sweep,
                    builder: (_, _) {
                      final inset = box * (30 / _designBox);
                      final travel = box - inset * 2;
                      return Positioned(
                        left: inset,
                        right: inset,
                        top: inset + travel * _sweep.value - 1,
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            color: context.eventColorOr(
                              (p) => p.actionPrimaryBg,
                              fwz: () => colors.accent,
                            ),
                            borderRadius: BorderRadius.circular(1),
                            boxShadow: [
                              BoxShadow(
                                color: context
                                    .eventColorOr(
                                      (p) => p.actionPrimaryBg,
                                      fwz: () => colors.accent,
                                    )
                                    .withValues(alpha: 0.5),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  if (widget.isProcessing)
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: context.eventRadii.or(
                          EventRadiusToken.xxxl,
                          fwz: 32,
                        ),
                        child: ColoredBox(
                          color: StaticColors.black.withValues(alpha: 0.45),
                          child: const Center(
                            child: FwzSpinner(color: StaticColors.white),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (widget.showStatus) ...[
              SizedBox(height: 50.h),
              _StatusPill(isProcessing: widget.isProcessing),
            ],
          ],
        );
      },
    );
  }
}

/// "Looking for a QR code…" (or "Checking…" while a code is handled).
class _StatusPill extends StatelessWidget {
  final bool isProcessing;

  const _StatusPill({required this.isProcessing});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Container(
        key: ValueKey(isProcessing),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: context.eventColorOr(
            (p) => p.bgSurfaceRaised,
            fwz: () => colors.surfaceRaised,
          ),
          borderRadius: context.eventRadii.or(EventRadiusToken.full, fwz: 999),
          border: Border.all(
            color: context.eventColorOr(
              (p) => p.borderDefault,
              fwz: () => colors.border,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isProcessing)
              SizedBox(
                width: 14.r,
                height: 14.r,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    context.eventColorOr(
                      (p) => p.actionPrimaryBg,
                      fwz: () => colors.accent,
                    ),
                  ),
                ),
              )
            else
              PhosphorIcon(
                PhosphorIconsBold.qrCode,
                size: 16.r,
                color: context.eventColorOr(
                  (p) => p.actionPrimaryBg,
                  fwz: () => colors.accent,
                ),
              ),
            SizedBox(width: 8.w),
            Text(
              isProcessing ? l10n.qrScannerChecking : l10n.qrScannerLooking,
              style: context.eventText
                  .or(
                    EventTextKind.labelMd,
                    fwz: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: context.eventColorOr(
                        (p) => p.textPrimary,
                        fwz: () => colors.ink,
                      ),
                    ),
                  )
                  ?.copyWith(
                    color: context.eventColorOr(
                      (p) => p.textPrimary,
                      fwz: () => colors.ink,
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Four rounded corner brackets traced on the box edge: [length] along each
/// side, rounded by [radius] at the corner.
class _CornerBracketsPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double length;
  final double stroke;

  const _CornerBracketsPainter({
    required this.color,
    required this.radius,
    required this.length,
    required this.stroke,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    // Inset by half the stroke so the bracket sits fully inside the box
    final h = stroke / 2;
    final r = radius;
    final l = length;
    final w = size.width;
    final ht = size.height;

    final path = Path()
      // Top-left
      ..moveTo(h, l)
      ..lineTo(h, r + h)
      ..arcToPoint(Offset(r + h, h), radius: Radius.circular(r))
      ..lineTo(l, h)
      // Top-right
      ..moveTo(w - l, h)
      ..lineTo(w - r - h, h)
      ..arcToPoint(Offset(w - h, r + h), radius: Radius.circular(r))
      ..lineTo(w - h, l)
      // Bottom-right
      ..moveTo(w - h, ht - l)
      ..lineTo(w - h, ht - r - h)
      ..arcToPoint(Offset(w - r - h, ht - h), radius: Radius.circular(r))
      ..lineTo(w - l, ht - h)
      // Bottom-left
      ..moveTo(l, ht - h)
      ..lineTo(r + h, ht - h)
      ..arcToPoint(Offset(h, ht - r - h), radius: Radius.circular(r))
      ..lineTo(h, ht - l);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CornerBracketsPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.length != length ||
      old.stroke != stroke;
}
