import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

class TopActions extends StatelessWidget {
  final bool showBackButton;
  final String? title;

  const TopActions({super.key, this.showBackButton = false, this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (showBackButton)
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: _circleIcon(PhosphorIconsBold.arrowLeft, context),
          ),

        if (title != null) ...[
          SizedBox(width: 12.w),
          Text(
            title!,
            style: context.eventText.or(
              EventTextKind.labelLg,
              fwz: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
        ],

        const Spacer(),
        SizedBox(height: 40.h),
      ],
    );
  }

  Widget _circleIcon(IconData icon, BuildContext context) {
    return Container(
      width: 35.r,
      height: 35.r,
      decoration: BoxDecoration(
        borderRadius: context.eventRadii.or(EventRadiusToken.full, fwz: 999),
        border: Border.all(
          color: context.eventColorOr(
            (p) => p.borderDefault,
            fwz: () => Theme.of(context).colorScheme.outline,
          ),
          width: 1.5,
        ),
      ),
      child: Icon(
        icon,
        size: 20.r,
        color: context.eventColorOr(
          (p) => p.textSecondary,
          fwz: () => Theme.of(context).colorScheme.onSecondaryContainer,
        ),
      ),
    );
  }
}
