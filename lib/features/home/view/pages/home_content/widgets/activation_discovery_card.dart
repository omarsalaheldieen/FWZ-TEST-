import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/activation/activation_model.dart';
import 'package:fwz/features/activations/model/activation_eligibility.dart';
import 'package:fwz/features/activations/view/widgets/activation_join_pill.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Fill-weight version of ActivationModel.activationPlatformIcon.
IconData _platformFillIcon(String platform) {
  switch (platform.toUpperCase()) {
    case 'PC':
      return PhosphorIconsFill.desktopTower;
    case 'WEB':
      return PhosphorIconsFill.globe;
    case 'MOBILE':
      return PhosphorIconsFill.deviceMobile;
    case 'PHYSICAL':
      return PhosphorIconsFill.mapPin;
    case 'PLAYSTATION':
    case 'XBOX':
    case 'ARCADE':
      return PhosphorIconsFill.gameController;
    default:
      return PhosphorIconsFill.gameController;
  }
}

/// Compact Home teaser card for an activation: cover photo, badges, platform,
/// win points and an icon-only Join pill.
class ActivationDiscoveryCard extends StatelessWidget {
  final ActivationModel activation;
  final VoidCallback onTap;

  /// Card size in design units (smaller than ActivationGridCard).
  static const double width = 133;
  static const double height = 148;

  const ActivationDiscoveryCard({
    super.key,
    required this.activation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Over the cover photo: the event's always-dark tokens, both modes.
    final media = context.eventMediaColors;
    final l10n = AppLocalizations.of(context)!;
    final isActive = activation.isActive;
    // read(), not watch(): the parent section rebuilds on ticket changes.
    final userTickets = context.read<UserTicketsProvider>();
    final isLocked = activation.isLockedFor(userTickets);
    // No ticket used today: hide the Join pill.
    final hasCheckedInToday = userTickets.hasAnyUsedTicketToday;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width.w,
        height: height.h,
        decoration: BoxDecoration(
          borderRadius: context.eventRadii.xl,
          color: context.eventColors.borderSubtle,
        ),
        // Image clipped inside a 1px inset so it never covers the border.
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              context.eventRadii.value(EventRadiusToken.xl) - 1,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Cover photo
                AppNetworkImage(
                  imageUrl: activation.displayImage,
                  fit: BoxFit.cover,
                  errorWidget: ColoredBox(
                    color: context.eventColors.bgSurfaceRaised,
                  ),
                ),

                // Bottom scrim for text legibility
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.transparent,
                        media.bgCanvas,
                      ],
                      stops: const [0.0, 0.35, 0.75],
                    ),
                  ),
                ),

                // Inactive: a flat dim over the whole card
                if (!isActive)
                  Container(color: media.bgCanvas.withValues(alpha: 0.65)),

                // Tier-locked: the same flat dim (active cards only)
                if (isActive && isLocked)
                  Container(color: media.bgCanvas.withValues(alpha: 0.65)),

                Padding(
                  padding: EdgeInsets.all(8.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top badges, hidden when inactive
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (isActive && activation.isFeatured)
                            _AccentBadge(
                              icon: PhosphorIconsFill.fire,
                              bg: media.bgCanvas.withValues(alpha: 0.72),
                              border: context.eventColors.statusInfoBorder,
                              fg: context.eventColors.statusInfoFg,
                            )
                          else
                            const SizedBox.shrink(),
                          if (isActive && activation.isDoubled)
                            _AccentBadge(
                              icon: PhosphorIconsFill.lightning,
                              bg: media.statusDangerFg,
                              border: media.statusDangerFg,
                              fg: media.textOnPrimary,
                            ),
                        ],
                      ),

                      const Spacer(),

                      // Title
                      Text(
                        activation.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.eventText
                            .style(EventTextKind.labelLg)
                            .copyWith(color: MediaColors.text),
                      ),
                      SizedBox(height: 6.h),

                      // Platform, win points and Join pill
                      Row(
                        children: [
                          // Platform: accent icon, off-white text
                          PhosphorIcon(
                            _platformFillIcon(activation.platform),
                            size: 11.r,
                            color: context.eventColors.actionPrimaryBg,
                          ),
                          SizedBox(width: 3.w),
                          Text(
                            activation.platform.activationPlatformLabel,
                            style: context.eventText
                                .style(EventTextKind.badge)
                                .copyWith(color: media.textSecondary),
                          ),
                          SizedBox(width: 8.w),
                          // Win points
                          PhosphorIcon(
                            PhosphorIconsFill.lightning,
                            size: 11.r,
                            color: context.eventColors.actionPrimaryBg,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            '${activation.winScore}',
                            style: context.eventText
                                .style(EventTextKind.badge)
                                .copyWith(color: media.textSecondary),
                          ),
                          const Spacer(),
                          // Join pill, only when joinable
                          if (isActive && !isLocked && hasCheckedInToday)
                            ActivationJoinPill(
                              activation: activation,
                              iconOnly: true,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Inactive badge, centered (no Join pill when inactive)
                if (!isActive)
                  Center(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: media.bgCanvas.withValues(alpha: 0.72),
                        border: Border.all(
                          color: context.eventColors.statusDangerBorder,
                        ),
                        borderRadius: context.eventRadii.full,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PhosphorIcon(
                            PhosphorIconsBold.xCircle,
                            size: 10.r,
                            color: context.eventColors.statusDangerFg,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            l10n.activationsInactiveBadge,
                            style: context.eventText
                                .style(EventTextKind.badge)
                                .copyWith(
                                  color: context.eventColors.statusDangerFg,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Locked overlay: padlock + tier names, centered
                if (isActive && isLocked)
                  Center(
                    child: _LockedTypesBox(
                      types: activation.lockedBoxTicketTypes,
                      lockedTypes: activation.lockedBoxLockedTicketTypes,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Small circular badge (Featured / Bonus): tinted background in dark mode,
class _AccentBadge extends StatelessWidget {
  final IconData icon;
  final Color bg;
  final Color border;
  final Color fg;

  const _AccentBadge({
    required this.icon,
    required this.bg,
    required this.border,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22.r,
      height: 22.r,
      decoration: BoxDecoration(
        borderRadius: context.eventRadii.full,
        color: bg,
        border: Border.all(color: border, width: 1),
      ),
      child: Center(
        child: PhosphorIcon(icon, size: 12.r, color: fg),
      ),
    );
  }
}

// Locked box: padlock + tier names (the eligible tiers, or the excluded
// ones when no tier is eligible)
class _LockedTypesBox extends StatelessWidget {
  final List<ActivationTicketTypeRef> types;
  final List<ActivationTicketTypeRef> lockedTypes;

  const _LockedTypesBox({required this.types, required this.lockedTypes});

  @override
  Widget build(BuildContext context) {
    final media = context.eventMediaColors;
    // Eligible tiers first; the excluded list only when there are none.
    final displayTypes = types.isNotEmpty ? types : lockedTypes;

    return Container(
      constraints: BoxConstraints(maxWidth: 108.w),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: media.bgCanvas.withValues(alpha: 0.72),
        border: Border.all(
          color: context.eventColors.borderDefault,
          width: 1.2,
        ),
        borderRadius: context.eventRadii.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(
            PhosphorIconsFill.lock,
            size: 12.r,
            color: MediaColors.text,
          ),
          SizedBox(height: 2.h),
          for (final t in displayTypes)
            Padding(
              padding: EdgeInsets.only(top: 1.h),
              child: Text(
                t.title.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.eventText
                    .style(EventTextKind.badge)
                    .copyWith(color: MediaColors.text),
              ),
            ),
        ],
      ),
    );
  }
}
