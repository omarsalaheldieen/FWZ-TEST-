import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// "Currently holding" card on the switch sheet: the source ticket's title,
/// tier and date, and price.
class SwitchCurrentTicketCard extends StatelessWidget {
  final String title;
  final String priceDisplay;
  final String currency;
  final String tierAndDate;
  final Color tierColor;

  const SwitchCurrentTicketCard({
    super.key,
    required this.title,
    required this.priceDisplay,
    required this.currency,
    required this.tierAndDate,
    required this.tierColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final bg = context.eventColorOr((p) => p.statusInfoFg, fwz: () => context.appColors.info).withValues(alpha: 0.14);
    final border = context.eventColorOr((p) => p.statusInfoFg, fwz: () => context.appColors.info);
    final subText = context.eventColorOr((p) => p.textSecondary, fwz: () => context.appColors.inkMuted);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
        border: Border.all(color: border.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.switchCurrentlyHoldingLabel,
            style: context.eventText.or(EventTextKind.badgeWide, fwz: theme.textTheme.bodySmall?.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
            ))?.copyWith(color: context.appColors.isFwz ? null : context.eventColors.textTertiary),
          ),
          SizedBox(height: 8.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: title and tier/date
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.eventText.or(EventTextKind.labelLg, fwz: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      )),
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
                              style: context.eventText.or(EventTextKind.bodySm, fwz: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 12.sp,
                                color: subText,
                              ))?.copyWith(color: subText),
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
              // Right: price
              SizedBox(width: 8.w),
              Text(
                '$currency $priceDisplay',
                style: context.eventText.or(EventTextKind.labelLg, fwz: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 16.sp,
                )),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
