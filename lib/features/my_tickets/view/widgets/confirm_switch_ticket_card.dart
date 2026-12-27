import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/cart/model/cart_model.dart' show formatCartPercent;
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

enum ConfirmSwitchCardVariant { from, to }

/// Switch confirm FROM (grey) or TO (green) ticket card; the cart flow also
/// passes a struck-through original price and a code pill.
class ConfirmSwitchTicketCard extends StatelessWidget {
  final ConfirmSwitchCardVariant variant;
  final String label;
  final String pillText;
  final String title;
  final String tierAndDate;
  final Color tierColor;
  final String priceDisplay;
  final String currency;

  /// Pre-discount price, struck through under [priceDisplay] when different.
  final String? originalPriceDisplay;

  /// Redemption code (e.g. "VIPONLY1") for the code pill.
  final String? codeLabel;

  /// The code's discount percentage (e.g. 99 for "-99%"). Both this and
  /// [codeLabel] must be non-null/non-empty for the pill to render.
  final double? codeDiscountPercent;

  const ConfirmSwitchTicketCard({
    super.key,
    required this.variant,
    required this.label,
    required this.pillText,
    required this.title,
    required this.tierAndDate,
    required this.tierColor,
    required this.priceDisplay,
    required this.currency,
    this.originalPriceDisplay,
    this.codeLabel,
    this.codeDiscountPercent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isFrom = variant == ConfirmSwitchCardVariant.from;

    final Color bg;
    final Color border;
    final Color pillBg;
    final Color pillBorder;
    final Color pillTextColor;
    final IconData pillIcon;

    if (isFrom) {
      bg = context.eventColorOr(
        (p) => p.bgSurfaceRaised,
        fwz: () => context.appColors.tile,
      );
      border = context.eventColorOr(
        (p) => p.borderDefault,
        fwz: () => context.appColors.panelBorder,
      );
      pillBg = context
          .eventColorOr(
            (p) => p.statusDangerFg,
            fwz: () => context.appColors.danger,
          )
          .withValues(alpha: 0.14);
      pillBorder = context
          .eventColorOr(
            (p) => p.statusDangerFg,
            fwz: () => context.appColors.danger,
          )
          .withValues(alpha: 0.5);
      pillTextColor = context.eventColorOr(
        (p) => p.statusDangerFg,
        fwz: () => context.appColors.danger,
      );
      pillIcon = PhosphorIconsBold.clockCountdown;
    } else {
      bg = context
          .eventColorOr(
            (p) => p.statusSuccessFg,
            fwz: () => context.appColors.success,
          )
          .withValues(alpha: 0.14);
      border = context
          .eventColorOr(
            (p) => p.statusSuccessFg,
            fwz: () => context.appColors.success,
          )
          .withValues(alpha: 0.5);
      pillBg = context
          .eventColorOr(
            (p) => p.statusSuccessFg,
            fwz: () => context.appColors.success,
          )
          .withValues(alpha: 0.14);
      pillBorder = context
          .eventColorOr(
            (p) => p.statusSuccessFg,
            fwz: () => context.appColors.success,
          )
          .withValues(alpha: 0.5);
      pillTextColor = context.eventColorOr(
        (p) => p.statusSuccessFg,
        fwz: () => context.appColors.success,
      );
      pillIcon = PhosphorIconsBold.ticket;
    }

    final subText = context.eventColorOr(
      (p) => p.textSecondary,
      fwz: () => context.appColors.inkMuted,
    );

    final hasOriginalPrice =
        originalPriceDisplay != null &&
        originalPriceDisplay!.isNotEmpty &&
        originalPriceDisplay != priceDisplay;
    final hasCodePill =
        codeLabel != null &&
        codeLabel!.isNotEmpty &&
        codeDiscountPercent != null;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: label and pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: context.eventText
                    .or(
                      EventTextKind.labelMd,
                      fwz: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12.sp,
                        color: subText,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                    ?.copyWith(color: subText),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: pillBg,
                  borderRadius: context.eventRadii.or(
                    EventRadiusToken.full,
                    fwz: 999,
                  ),
                  border: Border.all(color: pillBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PhosphorIcon(pillIcon, size: 12.r, color: pillTextColor),
                    SizedBox(width: 4.w),
                    Text(
                      pillText,
                      style: context.eventText
                          .or(
                            EventTextKind.badge,
                            fwz: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                              color: pillTextColor,
                            ),
                          )
                          ?.copyWith(color: pillTextColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          // Row 2: title and tier/date, then price
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.eventText.or(
                        EventTextKind.labelLg,
                        fwz: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 16.sp,
                        ),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (tierAndDate.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          PhosphorIcon(
                            PhosphorIconsFill.ticket,
                            size: 14.r,
                            color: tierColor,
                          ),
                          SizedBox(width: 4.w),
                          Flexible(
                            child: Text(
                              tierAndDate,
                              style: context.eventText
                                  .or(
                                    EventTextKind.bodySm,
                                    fwz: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 12.sp,
                                      color: subText,
                                    ),
                                  )
                                  ?.copyWith(color: subText),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              // Price column — bold price, plus a smaller struck-through
              // original price underneath when [hasOriginalPrice].
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$currency $priceDisplay',
                    style: context.eventText.or(
                      EventTextKind.labelLg,
                      fwz: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                  ),
                  if (hasOriginalPrice) ...[
                    SizedBox(height: 2.h),
                    Text(
                      '$currency $originalPriceDisplay',
                      style: context.eventText
                          .or(
                            EventTextKind.bodySm,
                            fwz: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11.sp,
                              color: subText,
                              decoration: TextDecoration.lineThrough,
                              decorationColor: subText,
                            ),
                          )
                          ?.copyWith(
                            color: subText,
                            decoration: TextDecoration.lineThrough,
                            decorationColor: subText,
                          ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          // Row 3: code pill ("{code} · -{percent}%")
          if (hasCodePill) ...[
            SizedBox(height: 10.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: context.eventColorOr(
                  (p) => p.bgCanvas,
                  fwz: () => theme.scaffoldBackgroundColor,
                ),
                border: Border.all(
                  color: context.eventColorOr(
                    (p) => p.actionPrimaryBg,
                    fwz: () => context.appColors.accent,
                  ),
                  width: 1,
                ),
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.full,
                  fwz: 10,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PhosphorIcon(
                    PhosphorIconsFill.tag,
                    size: 12.r,
                    color: context.eventColorOr(
                      (p) => p.actionPrimaryBg,
                      fwz: () => context.appColors.accent,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    '${codeLabel!} · -${formatCartPercent(codeDiscountPercent!)}%',
                    style: context.eventText
                        .or(
                          EventTextKind.metaMedium,
                          fwz: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w600,
                            color: context.eventColorOr(
                              (p) => p.textPrimary,
                              fwz: () => context.appColors.ink,
                            ),
                          ),
                        )
                        ?.copyWith(
                          color: context.eventColorOr(
                            (p) => p.textPrimary,
                            fwz: () => context.appColors.ink,
                          ),
                        ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
