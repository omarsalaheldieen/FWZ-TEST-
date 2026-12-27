import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/activation/activation_model.dart';
import 'package:fwz/features/activations/model/activation_eligibility.dart';
import 'package:fwz/features/activations/view/widgets/activation_join_pill.dart';
import 'package:fwz/features/activations/view/widgets/activation_sponsors_grid.dart';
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

/// Featured-carousel hero card: cover photo, badges, title, Join pill,
/// stats and sponsors. Inactive or tier-locked cards are dimmed.
class ActivationHeroCard extends StatelessWidget {
  final ActivationModel activation;
  final VoidCallback onTap;

  /// Card width: double.infinity (full width) or a fixed value (e.g. 300.w).
  final double width;

  const ActivationHeroCard({
    super.key,
    required this.activation,
    required this.onTap,
    this.width = double.infinity,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isActive = activation.isActive;
    final userTickets = context.read<UserTicketsProvider>();
    final isLocked = activation.isLockedFor(userTickets);
    // No ticket used today: hide Join. read(), not watch() (parent rebuilds).
    final hasCheckedInToday = context
        .read<UserTicketsProvider>()
        .hasAnyUsedTicketToday;
    // Theme-aware even though the card art is always dark.
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: 193.h,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: context.eventRadii.xxl),
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppNetworkImage(
              imageUrl: activation.displayImage,
              fit: BoxFit.cover,
              errorWidget: ColoredBox(color: context.eventColors.bgSurfaceRaised),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  // media/scrim-00 → media/scrim-90
                  colors: [
                    Colors.transparent,
                    MediaColors.scrim90,
                  ],
                  stops: [0.2, 1.0],
                ),
              ),
            ),
            // Inactive: one flat dim over the whole card
            if (!isActive)
              Container(
                color: context.eventMediaColors.bgCanvas.withValues(alpha: 0.65),
              ),
            Padding(
              padding: EdgeInsets.all(14.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badges, hidden when inactive. Featured isn't checked:
                  // the carousel only holds featured activations.
                  Row(
                    children: [
                      if (isActive) ...[
                        _Badge(
                          label: l10n.activationsFeaturedBadge,
                          bg: MediaColors.scrim72,
                          border: context.eventColors.statusInfoBorder,
                          fg: context.eventColors.statusInfoFg,
                          icon: PhosphorIconsFill.fire,
                        ),
                        if (activation.isDoubled) ...[
                          SizedBox(width: 8.w),
                          _Badge(
                            label: l10n.activationsBonusBadge,
                            bg: MediaColors.scrim72,
                            border: context.eventColors.statusDangerBorder,
                            fg: context.eventColors.statusDangerFg,
                            icon: PhosphorIconsFill.lightning,
                          ),
                        ],
                      ],
                    ],
                  ),
                  const Spacer(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          activation.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.eventText.style(EventTextKind.titleLg).copyWith(color: MediaColors.text),
                        ),
                      ),
                      if (isActive && !isLocked && hasCheckedInToday) ...[
                        SizedBox(width: 8.w),
                        // Join pill in its hero size variant
                        ActivationJoinPill(
                          activation: activation,
                          size: ActivationJoinPillSize.hero,
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 8.h),
                  // Platform, win points, queue
                  Row(
                    children: [
                      PhosphorIcon(
                        _platformFillIcon(activation.platform),
                        size: 14.r,
                        color: context.eventColors.textAccent,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        activation.platform.activationPlatformLabel,
                        style: context.eventText.style(EventTextKind.labelMd).copyWith(color: MediaColors.text.withValues(
                            alpha: 0.7,
                          )),
                      ),
                      SizedBox(width: 16.w),
                      // Win points
                      PhosphorIcon(
                        PhosphorIconsFill.lightning,
                        size: 14.r,
                        color: context.eventColors.textAccent,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        '${activation.winScore}',
                        style: context.eventText.style(EventTextKind.labelMd).copyWith(color: MediaColors.text.withValues(
                            alpha: 0.7,
                          )),
                      ),
                      SizedBox(width: 16.w),
                      // Live queue count
                      PhosphorIcon(
                        PhosphorIconsFill.usersFour,
                        size: 14.r,
                        color: context.eventColors.textAccent,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        l10n.activationsCapacity(
                          activation.queueCount.toString(),
                        ),
                        style: context.eventText.style(EventTextKind.labelMd).copyWith(color: MediaColors.text70),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: 120.w,
                        child: ActivationSponsorsGrid(
                          sponsors: activation.booth.sponsors,
                          isDark: isDark,
                          logoHeight: 16,
                          maxPerRow: 2,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Inactive badge, centred (no Join button when inactive)
            if (!isActive)
              Center(
                child: _Badge(
                  label: l10n.activationsInactiveBadge,
                  bg: MediaColors.scrim72,
                  border: context.eventColors.statusDangerBorder,
                  fg: context.eventColors.statusDangerFg,
                  icon: PhosphorIconsBold.xCircle,
                ),
              ),
            if (isActive && isLocked)
              Container(
                color: context.eventMediaColors.bgCanvas.withValues(alpha: 0.65),
              ),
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
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color border;
  final Color fg;
  final IconData icon;

  const _Badge({
    required this.label,
    required this.bg,
    required this.border,
    required this.fg,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border, width: 1),
        borderRadius: context.eventRadii.full,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(icon, size: 12.r, color: fg),
          SizedBox(width: 4.w),
          Text(
            label,
            style: context.eventText.style(EventTextKind.labelMd).copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}

// Locked box: padlock + tier names (same as the grid card's)
class _LockedTypesBox extends StatelessWidget {
  final List<ActivationTicketTypeRef> types;
  final List<ActivationTicketTypeRef> lockedTypes;

  const _LockedTypesBox({required this.types, required this.lockedTypes});

  @override
  Widget build(BuildContext context) {
    // Eligible tiers first; the excluded list only when there are none.
    final displayTypes = types.isNotEmpty ? types : lockedTypes;

    return Container(
      constraints: BoxConstraints(maxWidth: 150.w),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: MediaColors.scrim72,
        border: Border.all(
          color: context.eventColors.borderDefault,
          width: 1.5,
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
              padding: EdgeInsets.only(top: 2.h),
              child: Text(
                t.title.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.eventText.style(EventTextKind.buttonSm).copyWith(color: MediaColors.text),
              ),
            ),
        ],
      ),
    );
  }
}
