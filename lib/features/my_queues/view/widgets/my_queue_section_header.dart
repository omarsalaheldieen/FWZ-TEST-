import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:material_ui/material_ui.dart';

/// Muted label above each My Queues section (lightSubText in light mode).
class MyQueueSectionHeader extends StatelessWidget {
  final String label;
  const MyQueueSectionHeader(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: context.eventColors.textTertiary),
    );
  }
}
