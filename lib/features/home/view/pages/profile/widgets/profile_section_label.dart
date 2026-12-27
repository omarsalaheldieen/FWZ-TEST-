import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:material_ui/material_ui.dart';

/// Uppercase section caption above a settings group.
class ProfileSectionLabel extends StatelessWidget {
  final String label;
  const ProfileSectionLabel({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.only(top: 8.h),
      child: Text(
        label.toUpperCase(),
        style: context.eventText.or(EventTextKind.buttonSm, fwz: theme.textTheme.labelSmall?.copyWith(
          color: context.eventColorOr((p) => p.textSecondary, fwz: () => Theme.of(context).colorScheme.onSecondaryContainer),
          fontSize: 12.sp,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
        ))?.copyWith(color: context.eventColorOr((p) => p.textSecondary, fwz: () => Theme.of(context).colorScheme.onSecondaryContainer)),
      ),
    );
  }
}
