import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Tinted icon circle for notification cards: [tone] at 14% fill, 40%
/// ring, full-strength glyph.
class NotifIconCircle extends StatelessWidget {
  const NotifIconCircle({
    super.key,
    required this.iconData,
    required this.tone,
  });

  final IconData iconData;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40.r,
      height: 40.r,
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.14),
        borderRadius: context.eventRadii.or(EventRadiusToken.full, fwz: 999),
        border: Border.all(color: tone.withValues(alpha: 0.4)),
      ),
      child: Center(
        child: PhosphorIcon(iconData, size: 20.r, color: tone),
      ),
    );
  }
}
