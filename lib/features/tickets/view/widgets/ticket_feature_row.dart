import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/ticket/ticket_feature_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:shimmer/shimmer.dart';

/// Shimmer rows for the Features section while its separate fetch runs
/// (sized like [TicketFeatureRow], so nothing jumps).
class TicketFeatureListLoading extends StatelessWidget {
  final bool isDark;
  final int count;

  const TicketFeatureListLoading({
    super.key,
    required this.isDark,
    this.count = 3,
  });

  @override
  Widget build(BuildContext context) {
    final base = context.eventColors.shimmerBase;
    final highlight = context.eventColors.shimmerHighlight;

    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: Column(
        children: List.generate(
          count,
          (_) => Container(
            width: double.infinity,
            height: 34.h,
            margin: EdgeInsets.only(bottom: 8.h),
            decoration: BoxDecoration(
              color: context.eventColors.shimmerBase,
              borderRadius: context.eventRadii.sm,
            ),
          ),
        ),
      ),
    );
  }
}

/// Bordered feature row: bullet dot, name and an optional trailing pill.
/// Shared by TicketDetailSheet and MyTicketDetailSheet.
class TicketFeatureRow extends StatelessWidget {
  final String label;
  final bool isDark;
  final Widget? trailing;

  const TicketFeatureRow({
    super.key,
    required this.label,
    required this.isDark,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final accent = context.eventColors.actionPrimaryBg;
    final bg = context.eventColors.textPrimary.withValues(alpha: 0.06);
    final borderColor = context.eventColors.borderDefault;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: borderColor, width: 1),
        borderRadius: context.eventRadii.sm,
      ),
      child: Row(
        children: [
          // Bullet dot (no per-type icon)
          Container(
            width: 7.r,
            height: 7.r,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              label,
              style: context.eventText
                  .style(EventTextKind.labelLg)
                  .copyWith(color: accent),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (trailing != null) ...[SizedBox(width: 8.w), trailing!],
        ],
      ),
    );
  }
}

/// Plain feature rows for a ticket not yet owned (TicketDetailSheet); empty
/// when there are no features.
class TicketFeatureList extends StatelessWidget {
  final List<TicketFeatureModel> features;
  final bool isDark;

  const TicketFeatureList({
    super.key,
    required this.features,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    if (features.isEmpty) return const SizedBox.shrink();
    return Column(
      children: features
          .map((f) => TicketFeatureRow(label: f.name, isDark: isDark))
          .toList(),
    );
  }
}

/// An owned ticket's feature rows with status pills, shared by
/// MyTicketDetailSheet and TicketDetailSheet.
class OwnedTicketFeatureList extends StatelessWidget {
  final List<UserTicketFeatureModel> features;
  final bool isDark;

  /// featureId of the CODE feature being revealed (its pill spins).
  final String? revealingFeatureId;

  /// featureId → revealed code, seeded with codes the API already sent, so
  /// those re-open the sheet without a reveal call.
  final Map<String, String> revealedCodes;

  /// CODE pill tap; the caller reveals and opens TicketCodeRevealSheet.
  final ValueChanged<UserTicketFeatureModel> onFeatureTap;

  const OwnedTicketFeatureList({
    super.key,
    required this.features,
    required this.isDark,
    required this.revealingFeatureId,
    required this.revealedCodes,
    required this.onFeatureTap,
  });

  @override
  Widget build(BuildContext context) {
    if (features.isEmpty) return const SizedBox.shrink();
    return Column(
      children: features.map((f) {
        return TicketFeatureRow(
          label: f.name,
          isDark: isDark,
          trailing: buildFeatureTrailing(
            context,
            f,
            isDark,
            revealingFeatureId == f.featureId,
            () => onFeatureTap(f),
          ),
        );
      }).toList(),
    );
  }
}

/// Trailing pill per feature: Scan / Scanned, View Code, Coming Soon, or
/// none for TEXT.
Widget? buildFeatureTrailing(
  BuildContext context,
  UserTicketFeatureModel f,
  bool isDark,
  bool isRevealing,
  VoidCallback onTap,
) {
  final l10n = AppLocalizations.of(context)!;
  switch (f.type) {
    case TicketFeatureType.scan:
      final usedUp = f.quantity > 0 && (f.usedCount ?? 0) >= f.quantity;
      return StatusPill(
        label: usedUp ? l10n.ticketFeatureScanned : l10n.ticketFeatureScan,
        icon: PhosphorIconsBold.checkCircle,
        isDark: isDark,
        style: usedUp ? PillStyle.muted : PillStyle.success,
      );
    case TicketFeatureType.code:
      final interactive =
          f.codeStatus == TicketFeatureCodeStatus.available ||
          f.codeStatus == TicketFeatureCodeStatus.revealed;
      if (interactive) {
        return StatusPill(
          label: l10n.ticketFeatureViewCode,
          icon: PhosphorIconsBold.eye,
          isDark: isDark,
          style: PillStyle.accent,
          isLoading: isRevealing,
          onTap: onTap,
        );
      }
      return StatusPill(
        label: l10n.ticketFeatureComingSoon,
        isDark: isDark,
        style: PillStyle.muted,
      );
    case TicketFeatureType.text:
      return null;
    case TicketFeatureType.unknown:
      return StatusPill(
        label: l10n.ticketFeatureComingSoon,
        isDark: isDark,
        style: PillStyle.muted,
      );
  }
}

enum PillStyle { success, accent, muted }

/// Small status pill (optional tap and spinner); [icon] is not shown.
class StatusPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isDark;
  final PillStyle style;
  final bool isLoading;
  final VoidCallback? onTap;

  const StatusPill({
    super.key,
    required this.label,
    this.icon,
    required this.isDark,
    required this.style,
    this.isLoading = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    late final Color bg;
    late final Color fg;
    switch (style) {
      case PillStyle.success:
        bg = context.eventColors.statusSuccessBg;
        fg = context.eventColors.statusSuccessFg;
        break;
      case PillStyle.accent:
        bg = context.eventColors.actionPrimaryBg;
        fg = context.eventColors.textOnPrimary;
        break;
      case PillStyle.muted:
        bg = context.eventColors.stateHover;
        fg = context.eventColors.textTertiary;
        break;
    }

    final content = isLoading
        ? SizedBox(
            width: 12.r,
            height: 12.r,
            child: CircularProgressIndicator(strokeWidth: 1.5, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: context.eventText
                    .style(EventTextKind.badge)
                    .copyWith(color: fg),
              ),
            ],
          );

    final pill = Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: context.eventRadii.full,
        border: style == PillStyle.success
            ? Border.all(color: fg, width: 1)
            : null,
      ),
      child: content,
    );

    if (onTap == null) return pill;
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      behavior: HitTestBehavior.opaque,
      child: pill,
    );
  }
}
