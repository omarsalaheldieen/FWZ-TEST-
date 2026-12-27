import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/core/utils/hex_color.dart';
import 'package:fwz/data/models/activation/activation_model.dart';
import 'package:fwz/features/activations/view/widgets/activation_sponsors_grid.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Scrollable body of the activation sheet: title, points, queue,
/// requirements, sponsors and an info note. Win/Lose/Draw are point values.
class ActivationDetailContent extends StatelessWidget {
  final ActivationModel activation;

  const ActivationDetailContent({super.key, required this.activation});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Real brightness: this sheet follows the app theme (unlike the cards).
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TitleBlock(activation: activation, l10n: l10n),
        if ((activation.description ?? '').trim().isNotEmpty) ...[
          SizedBox(height: 8.h),
          Text(
            activation.description!.trim(),
            style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: context.eventColors.textSecondary),
          ),
        ],
        SizedBox(height: 16.h),
        _PointsCard(activation: activation, l10n: l10n),
        SizedBox(height: 12.h),
        _CapacityCard(activation: activation, l10n: l10n),
        SizedBox(height: 20.h),
        _JoinRequirements(l10n: l10n),
        if (activation.booth.sponsors.isNotEmpty) ...[
          SizedBox(height: 16.h),
          // Same shell and params as the ticket sheet's sponsors box
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: ActivationSponsorsGrid(
              sponsors: activation.booth.sponsors,
              isDark: isDark,
              logoHeight: 36,
              maxPerRow: 5,
            ),
          ),
        ],
        SizedBox(height: 16.h),
        _InfoNote(text: l10n.activationsInfoNote),
      ],
    );
  }
}

// Title block: tier chips + name
class _TitleBlock extends StatelessWidget {
  final ActivationModel activation;
  final AppLocalizations l10n;
  const _TitleBlock({required this.activation, required this.l10n});

  @override
  Widget build(BuildContext context) {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (activation.ticketTypes.isNotEmpty) ...[
          // One chip per ticket type, wrapping to a new line when needed
          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: [
              for (final tier in activation.ticketTypes)
                _TierChip(ticketType: tier),
            ],
          ),
          SizedBox(height: 8.h),
        ],
        Text(
          activation.name,
          style: context.eventText.style(EventTextKind.displayLg).copyWith(color: context.eventColors.textPrimary),
        ),
      ],
    );
  }
}

// Single ticket-tier chip
class _TierChip extends StatelessWidget {
  final ActivationTicketTypeRef ticketType;
  const _TierChip({required this.ticketType});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tierColor = parseHexColor(ticketType.iconColor);

    return Container(
      height: 18.h,
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      decoration: BoxDecoration(
        color: context.eventColors.bgSurfaceRaised,
        borderRadius: context.eventRadii.full,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(
            PhosphorIconsFill.ticket,
            size: 12.r,
            color: tierColor ?? theme.textTheme.bodyMedium?.color,
          ),
          SizedBox(width: 4.w),
          Text(
            ticketType.title,
            style: context.eventText.style(EventTextKind.bodySm).copyWith(color: context.eventColors.textPrimary),
          ),
        ],
      ),
    );
  }
}

// Points card (platform + Win/Lose/Draw point values)
class _PointsCard extends StatelessWidget {
  final ActivationModel activation;
  final AppLocalizations l10n;
  const _PointsCard({required this.activation, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final subText = context.eventColors.textSecondary;

    return _InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fixed first column so the second starts mid-card, as designed
          Row(
            children: [
              SizedBox(
                width: 176.w,
                child: Text(
                  l10n.activationsDetailPlatformLabel,
                  style: context.eventText.style(EventTextKind.badgeWide).copyWith(color: context.eventColors.textTertiary),
                ),
              ),
              Text(
                l10n.activationsDetailScoreLabel,
                style: context.eventText.style(EventTextKind.badgeWide).copyWith(color: context.eventColors.textTertiary),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 176.w,
                child: Text(
                  activation.platform.activationPlatformLabel,
                  style: context.eventText.style(EventTextKind.bodyLgMedium),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Wider gap between Lose and Draw
                    Row(
                      children: [
                        Text(
                          l10n.activationsScoreWin,
                          style: context.eventText.style(EventTextKind.badgeWide).copyWith(color: context.eventColors.statusSuccessFg),
                        ),
                        Text('  |  ', style: context.eventText.style(EventTextKind.bodyMd)),
                        Text(
                          l10n.activationsScoreLose,
                          style: context.eventText.style(EventTextKind.badgeWide).copyWith(color: context.eventColors.statusDangerFg),
                        ),
                        SizedBox(width: 10.w),
                        Text('|  ', style: context.eventText.style(EventTextKind.bodyMd)),
                        Text(
                          l10n.activationsScoreDraw,
                          style: context.eventText.style(EventTextKind.badgeWide).copyWith(color: subText),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Text(
                          '+${activation.winScore}',
                          style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: context.eventColors.textPrimary),
                        ),
                        const SizedBox(width: 18),
                        Text(
                          '+${activation.loseScore}',
                          style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: context.eventColors.textPrimary),
                        ),
                        SizedBox(width: 30.w),
                        Text(
                          '+${activation.drawScore}',
                          // Dedicated draw grey (not subText)
                          style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: context.eventColors.textPrimary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (activation.maxScorePerUser != null) ...[
            SizedBox(height: 8.h),
            Text(
              l10n.activationsMaxScoreNote(
                activation.maxScorePerUser.toString(),
              ),
              style: context.eventText.style(EventTextKind.bodySm).copyWith(color: subText),
            ),
          ],
        ],
      ),
    );
  }
}

// Capacity card: platform + live queue count, left-aligned
class _CapacityCard extends StatelessWidget {
  final ActivationModel activation;
  final AppLocalizations l10n;
  const _CapacityCard({required this.activation, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final subText = context.eventColors.textAccent;

    return _InfoCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          PhosphorIcon(
            activation.platform.activationPlatformIcon,
            size: 16.r,
            color: subText,
          ),
          SizedBox(width: 4.w),
          Text(
            activation.platform.activationPlatformLabel,
            style: context.eventText.style(EventTextKind.badge).copyWith(color: context.eventColors.textPrimary),
          ),
          SizedBox(width: 16.w),
          PhosphorIcon(PhosphorIconsFill.usersFour, size: 16.r, color: subText),
          SizedBox(width: 4.w),
          Flexible(
            child: Text(
              l10n.activationsWaitingCapacity(activation.queueCount.toString()),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.eventText.style(EventTextKind.badge).copyWith(color: context.eventColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

// Join requirements: informational rows (no per-user pass/fail)
class _JoinRequirements extends StatelessWidget {
  final AppLocalizations l10n;
  const _JoinRequirements({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final subText = context.eventColors.textAccent;

    final rows = <(IconData, String)>[
      (PhosphorIconsFill.ticket, l10n.activationsReqTicketEligible),
      (PhosphorIconsFill.clock, l10n.activationsReqCooldown),
      (PhosphorIconsFill.usersFour, l10n.activationsReqQueueLimit),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.activationsJoinRequirementsTitle,
          style: context.eventText.style(EventTextKind.titleMd),
        ),
        SizedBox(height: 10.h),
        SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < rows.length; i++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: i == rows.length - 1 ? 0 : 10.h,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PhosphorIcon(rows[i].$1, size: 16.r, color: subText),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          rows[i].$2,
                          style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: context.eventColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// Info note: theme-aware colours; the 1% dark bg and blurRadius 1 are
// deliberate hand-tuned values.
class _InfoNote extends StatelessWidget {
  final String text;
  const _InfoNote({required this.text});

  @override
  Widget build(BuildContext context) {
    final cardBg = context.eventColors.statusInfoBg;
    final borderColor = context.eventColors.statusInfoBorder;
    final textColor = context.eventColors.textPrimary;
    final iconBg = context.eventColors.statusInfoBg;
    final iconFg = context.eventColors.statusInfoFg;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: cardBg,
        border: Border.all(color: borderColor),
        borderRadius: context.eventRadii.xl,
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: 0.25),
            spreadRadius: 4,
            // Deliberate, hand-tuned value
            blurRadius: 1,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: context.eventRadii.md,
            ),
            alignment: Alignment.center,
            child: PhosphorIcon(
              PhosphorIconsBold.info,
              size: 22.r,
              color: iconFg,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              text,
              style: context.eventText.style(EventTextKind.bodySmLoose).copyWith(color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}

// Shared card shell
class _InfoCard extends StatelessWidget {
  final Widget child;
  const _InfoCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: context.eventColors.bgSurfaceRaised,
        border: Border.all(color: context.eventColors.borderSubtle),
        borderRadius: context.eventRadii.lg,
      ),
      child: child,
    );
  }
}
