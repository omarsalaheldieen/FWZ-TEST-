import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/core/utils/hex_color.dart';
import 'package:fwz/core/utils/ticket_date_format.dart';
import 'package:fwz/features/my_tickets/model/switch_candidate_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Radio-style option on the switch sheet: green border when selected, muted
/// and disabled when ineligible.
class SwitchCandidateCard extends StatelessWidget {
  final SwitchCandidateModel candidate;
  final bool isSelected;
  final VoidCallback? onTap;

  const SwitchCandidateCard({
    super.key,
    required this.candidate,
    required this.isSelected,
    this.onTap,
  });

  String _tierAndDate() {
    final date = formatEventDateShort(candidate.dateLabel);
    if (candidate.tierName.isEmpty) return date;
    if (date.isEmpty) return candidate.tierName;
    return '${candidate.tierName} - $date';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final ineligible = candidate.badge == SwitchCandidateBadge.ineligible;

    final Color bg;
    final Color border;
    final double borderWidth;
    if (ineligible) {
      bg = context.eventColorOr(
        (p) => p.bgSurfaceRaised,
        fwz: () => context.appColors.tile,
      );
      border = context.eventColorOr(
        (p) => p.borderDefault,
        fwz: () => context.appColors.panelBorder,
      );
      borderWidth = 1;
    } else if (isSelected) {
      bg = context.eventColorOr(
        (p) => p.bgCanvas,
        fwz: () => theme.scaffoldBackgroundColor,
      );
      border = context.eventColorOr(
        (p) => p.actionPrimaryBg,
        fwz: () => context.appColors.accent,
      );
      borderWidth = 3;
    } else {
      bg = context.eventColorOr(
        (p) => p.bgCanvas,
        fwz: () => theme.scaffoldBackgroundColor,
      );
      border = context.eventColorOr(
        (p) => p.borderDefault,
        fwz: () => context.appColors.panelBorder,
      );
      borderWidth = 1;
    }

    final subText = context.eventColorOr(
      (p) => p.textSecondary,
      fwz: () => context.appColors.inkMuted,
    );
    final mutedText = context.eventColorOr(
      (p) => p.textTertiary,
      fwz: () => context.appColors.hint,
    );

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
          border: Border.all(color: border, width: borderWidth),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Radio(isSelected: isSelected, ineligible: ineligible),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    candidate.title,
                    style: context.eventText
                        .or(
                          EventTextKind.labelLg,
                          fwz: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 16.sp,
                            color: ineligible ? mutedText : null,
                          ),
                        )
                        ?.copyWith(color: ineligible ? mutedText : null),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      PhosphorIcon(
                        PhosphorIconsFill.ticket,
                        size: 14.r,
                        color: ineligible
                            ? mutedText
                            : (parseHexColor(candidate.tierIconColorHex) ??
                                  mutedText),
                      ),
                      SizedBox(width: 4.w),
                      Flexible(
                        child: Text(
                          _tierAndDate(),
                          style: context.eventText
                              .or(
                                EventTextKind.bodySm,
                                fwz: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 12.sp,
                                  color: ineligible ? mutedText : subText,
                                ),
                              )
                              ?.copyWith(
                                color: ineligible ? mutedText : subText,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (!ineligible) ...[
                    SizedBox(height: 8.h),
                    _Pills(candidate: candidate, l10n: l10n, isDark: isDark),
                  ],
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${candidate.currency} ${candidate.priceDisplay}',
                  style: context.eventText
                      .or(
                        EventTextKind.labelLg,
                        fwz: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 16.sp,
                          color: ineligible ? mutedText : null,
                        ),
                      )
                      ?.copyWith(color: ineligible ? mutedText : null),
                ),
                if (!ineligible) ...[
                  SizedBox(height: 2.h),
                  Text(
                    candidate.badge == SwitchCandidateBadge.samePrice
                        ? l10n.switchNoChargeLabel
                        : l10n.switchPayDiffLabel(
                            candidate.currency,
                            candidate.diffDisplay,
                          ),
                    style: context.eventText
                        .or(
                          EventTextKind.bodySm,
                          fwz: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 10.sp,
                            color: subText,
                          ),
                        )
                        ?.copyWith(color: subText),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  final bool isSelected;
  final bool ineligible;
  const _Radio({required this.isSelected, required this.ineligible});

  @override
  Widget build(BuildContext context) {
    if (ineligible) {
      return Container(
        width: 20.r,
        height: 20.r,
        decoration: BoxDecoration(
          borderRadius: context.eventRadii.or(EventRadiusToken.full, fwz: 999),
          color: context.eventColorOr(
            (p) => p.stateHover,
            fwz: () => context.appColors.chip,
          ),
          border: Border.all(
            color: context.eventColorOr(
              (p) => p.borderDefault,
              fwz: () => context.appColors.panelBorder,
            ),
            width: 1.5,
          ),
        ),
      );
    }

    return Container(
      width: 20.r,
      height: 20.r,
      decoration: BoxDecoration(
        borderRadius: context.eventRadii.or(EventRadiusToken.full, fwz: 999),
        color: Colors.transparent,
        border: Border.all(
          color: isSelected
              ? context.eventColorOr(
                  (p) => p.actionPrimaryBg,
                  fwz: () => context.appColors.accent,
                )
              : (context.eventColorOr(
                  (p) => p.borderDefault,
                  fwz: () => context.appColors.panelBorder,
                )),
          width: 1.5,
        ),
      ),
      child: isSelected
          ? Center(
              child: Container(
                width: 12.r,
                height: 12.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.eventColorOr(
                    (p) => p.actionPrimaryBg,
                    fwz: () => context.appColors.accent,
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

class _Pills extends StatelessWidget {
  final SwitchCandidateModel candidate;
  final AppLocalizations l10n;
  final bool isDark;

  const _Pills({
    required this.candidate,
    required this.l10n,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    if (candidate.badge == SwitchCandidateBadge.samePrice) {
      return _Pill(
        text: l10n.switchPillSamePrice,
        bg: context.eventColorOr(
          (p) => p.bgSurfaceRaised,
          fwz: () => context.appColors.tile,
        ),
        border: context.eventColorOr(
          (p) => p.borderDefault,
          fwz: () => context.appColors.panelBorder,
        ),
        textColor: context.eventColorOr(
          (p) => p.textSecondary,
          fwz: () => context.appColors.inkMuted,
        ),
      );
    }

    return Wrap(
      spacing: 6.w,
      runSpacing: 6.h,
      children: [
        _Pill(
          text: l10n.switchPillUpgrade,
          bg: context
              .eventColorOr(
                (p) => p.statusSuccessFg,
                fwz: () => context.appColors.success,
              )
              .withValues(alpha: 0.14),
          border: context
              .eventColorOr(
                (p) => p.statusSuccessFg,
                fwz: () => context.appColors.success,
              )
              .withValues(alpha: 0.5),
          textColor: context.eventColorOr(
            (p) => p.statusSuccessFg,
            fwz: () => context.appColors.success,
          ),
        ),
        _Pill(
          text: l10n.switchPillPlusAmount(
            candidate.currency,
            candidate.diffDisplay,
          ),
          bg: context
              .eventColorOr(
                (p) => p.statusWarningFg,
                fwz: () => context.appColors.warning,
              )
              .withValues(alpha: 0.14),
          border: context
              .eventColorOr(
                (p) => p.statusWarningFg,
                fwz: () => context.appColors.warning,
              )
              .withValues(alpha: 0.5),
          textColor: context.eventColorOr(
            (p) => p.statusWarningFg,
            fwz: () => context.appColors.warning,
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color bg;
  final Color border;
  final Color textColor;

  const _Pill({
    required this.text,
    required this.bg,
    required this.border,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: context.eventRadii.or(EventRadiusToken.full, fwz: 999),
        border: Border.all(color: border),
      ),
      child: Text(
        text,
        style: context.eventText
            .or(
              EventTextKind.badge,
              fwz: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            )
            ?.copyWith(color: textColor),
      ),
    );
  }
}
