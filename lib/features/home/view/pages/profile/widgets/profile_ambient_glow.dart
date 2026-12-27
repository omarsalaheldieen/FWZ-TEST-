import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Two soft accent glows behind the More header (event themes only).
/// Place it first in a page-filling Stack; it ignores touches.
class ProfileAmbientGlow extends StatelessWidget {
  const ProfileAmbientGlow({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    if (colors.isFwz) return const SizedBox.shrink();
    final accent = context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => colors.accent);
    return PositionedDirectional(
      top: 0,
      start: 0,
      child: IgnorePointer(
        child: Stack(
          children: [
            _Glow(size: 240, color: accent.withValues(alpha: 0.34)),
            _Glow(size: 220, color: accent.withValues(alpha: 0.16)),
          ],
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  final double size;
  final Color color;

  const _Glow({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.r,
      height: size.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
          stops: const [0, 0.62],
        ),
      ),
    );
  }
}
