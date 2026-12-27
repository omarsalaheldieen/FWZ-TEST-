import 'dart:async';

import 'package:flutter/foundation.dart';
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

/// Activations grid card: cover photo with badges, then title, stats,
/// sponsor and Join. Inactive or tier-locked cards are dimmed.
class ActivationGridCard extends StatelessWidget {
  final ActivationModel activation;
  final VoidCallback onTap;

  /// true = fixed 173.w width; false = fills the parent (grid). Height 242.h.
  final bool compact;

  const ActivationGridCard({
    super.key,
    required this.activation,
    required this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final p = context.eventColors;
    final media = context.eventMediaColors;
    final isActive = activation.isActive;
    // read(), not watch(): the parent VM already rebuilds on ticket changes.
    final userTickets = context.read<UserTicketsProvider>();
    final isLocked = activation.isLockedFor(userTickets);
    // No ticket used today: hide the Join pill (no replacement indicator).
    final hasCheckedInToday = userTickets.hasAnyUsedTicketToday;
    final showJoin = isActive && !isLocked && hasCheckedInToday;
    // The body is on the theme surface, so sponsors use the mode's logo.
    final isDark = theme.brightness == Brightness.dark;
    final sponsorLogos = [
      for (final s in activation.booth.sponsors) ?s.logoUrl(isDark),
    ];

    final width = compact ? 173.w : double.infinity;
    final metaStyle = context.eventText.style(EventTextKind.badge).copyWith(color: p.textSecondary);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: 242.h,
        decoration: BoxDecoration(
          borderRadius: context.eventRadii.xl,
          color: context.eventColors.borderDefault,
        ),
        // Content clipped inside a 1px inset so it never covers the border.
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(context.eventRadii.value(EventRadiusToken.xl) - 1),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Cover photo over the whole card, independent of the body
                AppNetworkImage(
                  imageUrl: activation.displayImage,
                  fit: BoxFit.cover,
                  errorWidget: ColoredBox(color: p.bgSurfaceRaised),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        media.bgCanvas.withValues(alpha: 0),
                        media.bgCanvas.withValues(alpha: 0.9),
                      ],
                      stops: const [0.25, 1.0],
                    ),
                  ),
                ),
                // Hidden when inactive
                Padding(
                  padding: EdgeInsets.all(8.r),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (isActive && activation.isFeatured)
                          _Pill(
                            label: l10n.activationsFeaturedBadge,
                            bg: MediaColors.scrim72,
                            border: p.statusInfoBorder,
                            fg: p.statusInfoFg,
                            icon: PhosphorIconsFill.fire,
                          )
                        else
                          const SizedBox.shrink(),
                        if (isActive && activation.isDoubled)
                          _Pill(
                            label: l10n.activationsBonusBadge,
                            bg: MediaColors.scrim72,
                            border: p.statusDangerBorder,
                            fg: p.statusDangerFg,
                            icon: PhosphorIconsFill.lightning,
                          ),
                      ],
                    ),
                  ),
                ),

                // Body on the solid card surface (opaque), over the bottom
                // of the photo and only as tall as its content
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: ColoredBox(
                    color: Color.alphaBlend(p.bgSurface, p.bgCanvas),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(12.w, 5.h, 12.w, 10.h),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activation.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.eventText.style(EventTextKind.titleMd).copyWith(color: p.textPrimary),
                          ),
                          SizedBox(height: 4.h),

                          // Platform, win points, queue
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _Meta(
                                icon: _platformFillIcon(activation.platform),
                                label:
                                    activation.platform.activationPlatformLabel,
                                style: metaStyle,
                              ),
                              _Meta(
                                icon: PhosphorIconsFill.lightning,
                                label: '${activation.winScore}',
                                style: metaStyle,
                              ),
                              // Flexible: shrinks when space runs tight
                              Flexible(
                                child: _Meta(
                                  icon: PhosphorIconsFill.hourglass,
                                  label: '${activation.queueCount}',
                                  style: metaStyle,
                                ),
                              ),
                            ],
                          ),

                          if (sponsorLogos.isNotEmpty || showJoin) ...[
                            SizedBox(height: 8.h),
                            _Footer(
                              activation: activation,
                              sponsorLogos: sponsorLogos,
                              showJoin: showJoin,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),

                // Inactive: one flat dim over the whole card
                if (!isActive)
                  Container(color: media.bgCanvas.withValues(alpha: 0.65)),

                // Tier-locked: the same flat dim (active cards only)
                if (isActive && isLocked)
                  Container(color: media.bgCanvas.withValues(alpha: 0.65)),

                // Inactive badge, centred (no Join pill when inactive)
                if (!isActive)
                  Center(
                    child: _Pill(
                      label: l10n.activationsInactiveBadge,
                      bg: MediaColors.scrim72,
                      border: p.statusDangerBorder,
                      fg: p.statusDangerFg,
                      icon: PhosphorIconsBold.xCircle,
                    ),
                  ),

                // Locked overlay: padlock + tier names, centred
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

// Icon + value in the stats row
class _Meta extends StatelessWidget {
  final IconData icon;
  final String label;
  final TextStyle? style;

  const _Meta({required this.icon, required this.label, this.style});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PhosphorIcon(icon, size: 12.r, color: context.eventColors.textAccent),
        SizedBox(width: 4.w),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }
}

// Sponsor + Join row. No sponsor: Join spans the card. Several sponsors:
// one at a time, cross-fading.
class _Footer extends StatelessWidget {
  final ActivationModel activation;
  final List<String> sponsorLogos;
  final bool showJoin;

  const _Footer({
    required this.activation,
    required this.sponsorLogos,
    required this.showJoin,
  });

  @override
  Widget build(BuildContext context) {
    final join = ActivationJoinPill(activation: activation);

    if (sponsorLogos.isEmpty) {
      // Tight width makes the pill fill the row, label centred.
      return SizedBox(width: double.infinity, child: join);
    }

    return SizedBox(
      height: 30.h,
      child: Row(
        children: [
          Expanded(child: _SponsorFader(logos: sponsorLogos)),
          SizedBox(width: 8.w),
          // Fixed slot on the end, kept empty without Join so the sponsor
          // never spans the card; tight width centres the pill's label
          SizedBox(width: 80.w, child: showJoin ? join : null),
        ],
      ),
    );
  }
}

/// Shows one sponsor logo at a time, cross-fading every few seconds when
/// there are several.
class _SponsorFader extends StatefulWidget {
  final List<String> logos;

  const _SponsorFader({required this.logos});

  @override
  State<_SponsorFader> createState() => _SponsorFaderState();
}

class _SponsorFaderState extends State<_SponsorFader> {
  static const _interval = Duration(seconds: 3);
  static const _fade = Duration(milliseconds: 500);

  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  @override
  void didUpdateWidget(covariant _SponsorFader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.logos, widget.logos)) {
      _index = 0;
      _restart();
    }
  }

  void _restart() {
    _timer?.cancel();
    _timer = null;
    if (widget.logos.length < 2) return;
    _timer = Timer.periodic(_interval, (_) {
      if (!mounted) return;
      setState(() => _index = (_index + 1) % widget.logos.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.logos[_index % widget.logos.length];
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return AnimatedSwitcher(
      duration: reduceMotion ? Duration.zero : _fade,
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [...previous, ?current],
      ),
      child: AppNetworkImage(
        key: ValueKey(url),
        imageUrl: url,
        fit: BoxFit.contain,
        height: 30.h,
        // Decorative: nothing while loading or on error
        placeholder: const SizedBox.shrink(),
        errorWidget: const SizedBox.shrink(),
        imageBuilder: (context, provider) => Image(
          image: provider,
          fit: BoxFit.contain,
          alignment: AlignmentDirectional.centerStart,
          height: 30.h,
        ),
      ),
    );
  }
}

// Small badge (Featured / Bonus / Inactive)
class _Pill extends StatelessWidget {
  final String label;
  final Color bg;
  final Color border;
  final Color fg;
  final IconData icon;

  const _Pill({
    required this.label,
    required this.bg,
    required this.border,
    required this.fg,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border, width: 1),
        borderRadius: context.eventRadii.full,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(icon, size: 10.r, color: fg),
          SizedBox(width: 4.w),
          Text(
            label,
            style: context.eventText.style(EventTextKind.badge).copyWith(color: fg),
          ),
        ],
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
                style: context.eventText.style(EventTextKind.badge).copyWith(color: MediaColors.text),
              ),
            ),
        ],
      ),
    );
  }
}
