import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:material_ui/material_ui.dart';

/// Headline face: the theme's display face.
TextStyle? questsHeadline(
  BuildContext context, {
  required double size,
  Color? color,
  FontWeight weight = FontWeight.w800,
}) {
  return context.eventText
      .style(EventTextKind.displayFor(size))
      .copyWith(color: color ?? context.eventColors.textPrimary);
}

/// Body label (Inter Bold 13) for pills and status rows.
TextStyle? questsLabel(BuildContext context, Color color) {
  return context.eventText.style(EventTextKind.labelMd).copyWith(color: color);
}
