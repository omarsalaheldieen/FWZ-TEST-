import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/cart/model/cart_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// "Discount progress" banner: bar, tick scale (1 to target) and a CTA.
/// Intermediate tick percentages are interpolated; current/next are exact.
class CartDiscountProgressBanner extends StatelessWidget {
  final CartAccumulativeDiscountInfo info;

  const CartDiscountProgressBanner({super.key, required this.info});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;
    final breakpoints = info.tierBreakpointPercentages;

    final mutedColor = p.textSecondary;
    final currentColor = p.textPrimary;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: p.bgSurface,
        borderRadius: context.eventRadii.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.cartDiscountProgressLabel.toUpperCase(),
            style: context.eventText.style(EventTextKind.badgeWide).copyWith(color: mutedColor),
          ),
          SizedBox(height: 12.h),

          // Progress bar (eligible / target)
          ClipRRect(
            borderRadius: context.eventRadii.full,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    Container(
                      height: 8.h,
                      width: constraints.maxWidth,
                      color: p.bgSurfaceRaised,
                    ),
                    Container(
                      height: 8.h,
                      width: constraints.maxWidth * info.progress,
                      color: p.actionPrimaryBg,
                    ),
                  ],
                );
              },
            ),
          ),
          SizedBox(height: 10.h),

          // Tick scale, 1 to target ("+" on the last); spaceBetween keeps the
          // gaps equal
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(breakpoints.length, (i) {
              final ticketCount = i + 1;
              final isLast = i == breakpoints.length - 1;
              final isCurrent = ticketCount == info.eligibleItemCount;
              final numberLabel = isLast ? '$ticketCount+' : '$ticketCount';
              // Current tick: the server's exact value
              final percentValue = isCurrent
                  ? info.currentPercentage
                  : breakpoints[i];
              final percentLabel = '${formatCartPercent(percentValue)}%';
              final color = isCurrent ? currentColor : mutedColor;
              final kind = isCurrent
                  ? EventTextKind.labelMd
                  : EventTextKind.bodySm;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    numberLabel,
                    style: context.eventText
                        .style(kind)
                        .copyWith(color: color),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    percentLabel,
                    style: context.eventText
                        .style(kind)
                        .copyWith(color: color),
                  ),
                ],
              );
            }),
          ),
          SizedBox(height: 10.h),

          // CTA: unlock the next percentage, or "max unlocked"
          if (info.isMaxTier)
            Text(
              l10n.cartDiscountProgressMaxUnlocked,
              style: context.eventText.style(EventTextKind.bodySm).copyWith(color: p.statusSuccessFg),
            )
          else
            Text(
              l10n.cartDiscountProgressUnlockMore(
                formatCartPercent(
                  info.nextTierPercentage ?? info.maxDiscountPercentage,
                ),
              ),
              style: context.eventText.style(EventTextKind.bodySm).copyWith(color: p.actionSecondaryFg),
            ),
        ],
      ),
    );
  }
}
