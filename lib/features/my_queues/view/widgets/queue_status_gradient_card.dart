import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Gradient card for the called and playing queue states: static accent
/// border (thicker on the left), status pill and an optional footer.
class QueueStatusGradientCard extends StatelessWidget {
  final String? thumbnailUrl;
  final String title;
  final String subtitle;
  final IconData badgeIcon;
  final String badgeLabel;

  /// Dark end of the gradient (Alignment.topLeft) — also the status
  /// pill's (and any footer's) solid fill color.
  final Color anchorColor;

  /// Bright end of the gradient (Alignment.bottomRight).
  final Color brightColor;

  /// Static accent border, thin on three sides and thicker on the left.
  final Color borderColor;

  /// Status pill's icon/text color.
  final Color badgeTextColor;

  /// Status pill fill; defaults to [anchorColor].
  final Color? badgeBackgroundColor;

  /// Status pill outline; none when null.
  final Color? badgeBorderColor;

  /// Content under the header row — the info note (Playing) or the
  /// Leave button (Called). Null renders no footer at all.
  final Widget? footer;

  const QueueStatusGradientCard({
    super.key,
    required this.thumbnailUrl,
    required this.title,
    required this.subtitle,
    required this.badgeIcon,
    required this.badgeLabel,
    required this.anchorColor,
    required this.brightColor,
    required this.borderColor,
    required this.badgeTextColor,
    this.badgeBackgroundColor,
    this.badgeBorderColor,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    // Two layers: a thin ring on three sides plus a thick left border, which
    // renders more reliably than one Border with uneven widths.
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: borderColor, width: 1.5.w),
          right: BorderSide(color: borderColor, width: 1.5.w),
          bottom: BorderSide(color: borderColor, width: 1.5.w),
        ),
        borderRadius: context.eventRadii.xl,
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [anchorColor, brightColor],
          ),
          border: Border(
            left: BorderSide(color: borderColor, width: 6.w),
          ),
          borderRadius: context.eventRadii.xl,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: context.eventRadii.lg,
                  child: AppNetworkImage(
                    imageUrl: thumbnailUrl,
                    width: 46.r,
                    height: 46.r,
                    errorWidget: Container(
                      width: 46.r,
                      height: 46.r,
                      color: context.eventColors.bgSurfaceRaised,
                      child: Icon(
                        PhosphorIconsFill.gameController,
                        color: context.eventColors.textSecondary,
                        size: 22.r,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.eventText.style(EventTextKind.labelLg).copyWith(color: context.eventColors.textPrimary),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.eventText.style(EventTextKind.bodySm).copyWith(color: context.eventColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                // Status pill, filled with the gradient's dark anchor color
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBackgroundColor ?? anchorColor,
                    border: badgeBorderColor == null
                        ? null
                        : Border.all(color: badgeBorderColor!),
                    borderRadius: context.eventRadii.full,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(badgeIcon, size: 12.r, color: badgeTextColor),
                      SizedBox(width: 4.w),
                      Text(
                        badgeLabel,
                        style: context.eventText.style(EventTextKind.labelMd).copyWith(color: badgeTextColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (footer != null) ...[SizedBox(height: 12.h), footer!],
          ],
        ),
      ),
    );
  }
}

/// Playing-card footer: "results are reported automatically" note.
class QueueGradientInfoNote extends StatelessWidget {
  final Color anchorColor;
  final String message;

  /// Outline and icon tone (status colour); white when null.
  final Color? accentColor;

  /// Outline; defaults to white 18%.
  final Color? borderColor;

  const QueueGradientInfoNote({
    super.key,
    required this.anchorColor,
    required this.message,
    this.accentColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: anchorColor,
        border: Border.all(
          color: borderColor ?? MediaColors.text.withValues(alpha: 0.18),
        ),
        borderRadius: context.eventRadii.xl,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            PhosphorIconsBold.info,
            size: 14.r,
            color: accentColor ?? MediaColors.text,
          ),
          SizedBox(width: 6.w),
          Expanded(
            child: Text(
              message,
              style: context.eventText.style(EventTextKind.bodySm).copyWith(color: context.eventColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
