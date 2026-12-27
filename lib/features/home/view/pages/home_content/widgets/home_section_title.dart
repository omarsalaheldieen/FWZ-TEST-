import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Home section title in the event's ink, on the event theme's display
/// face.
class HomeSectionTitle extends StatelessWidget {
  final String text;
  final double fontSize;

  const HomeSectionTitle(this.text, {super.key, this.fontSize = 20});

  @override
  Widget build(BuildContext context) {
    final kind = EventTextKind.displayFor(fontSize);
    return Text(
      text,
      style: context.eventText
          .style(kind)
          .copyWith(color: context.eventColors.textPrimary),
    );
  }
}

/// Section title row: the title (a shimmer while [loading]) and an
/// optional "View all" link that runs [onViewAll].
class HomeSectionHeader extends StatelessWidget {
  final String title;
  final bool loading;
  final String? viewAllLabel;
  final VoidCallback? onViewAll;

  const HomeSectionHeader({
    super.key,
    required this.title,
    this.loading = false,
    this.viewAllLabel,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final link = context.eventColors.actionPrimaryBg;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          loading
              ? ShimmerBox(
                  width: 200.w,
                  height: 26.h,
                  borderRadius: context.eventRadius.sm,
                )
              : HomeSectionTitle(title),
          if (!loading && viewAllLabel != null && onViewAll != null)
            GestureDetector(
              onTap: onViewAll,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    viewAllLabel!,
                    style: context.eventText.style(EventTextKind.labelMd).copyWith(color: link),
                  ),
                  SizedBox(width: 2.w),
                  PhosphorIcon(
                    PhosphorIconsBold.caretRight,
                    size: 13.r,
                    color: link,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
