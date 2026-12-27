import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/app/providers/featured_games_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/marquee_band.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Shared box for the game logos so they read the same size, whatever
/// their shape.
const double _kGameBoxWidth = 92;
const double _kGameBoxHeight = 28;

/// Band content height and vertical padding (design units).
const double _kBandContentHeight = 34;
const double _kBandVerticalPadding = 8;

/// Whole-ribbon tilt.
const double _kBandRotationDegrees = -1.37;

/// "Featured Games" title over a tilted marquee of the event's game logos;
/// a skeleton until the first load settles, nothing (no gap either) when the
/// event has no games.
class FeaturedGamesStrip extends StatelessWidget {
  const FeaturedGamesStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FeaturedGamesProvider>();
    final games = provider.games;
    // First load not settled yet (no saved copy)
    if (games.isEmpty && !provider.hasData && !provider.hasError) {
      return const _FeaturedGamesSkeleton();
    }
    if (games.isEmpty) return const SizedBox.shrink();

    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;
    // Skeleton while a logo loads (design units: ShimmerBox scales them).
    final loading = ShimmerBox(
      width: _kGameBoxWidth,
      height: _kGameBoxHeight,
      borderRadius: context.eventRadii.px(EventRadiusToken.sm),
    );
    final failed = SizedBox(width: _kGameBoxWidth.w, height: _kGameBoxHeight.h);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            l10n.homeFeaturedGames,
            style: context.eventText
                .style(EventTextKind.badgeWide)
                .copyWith(color: p.textAccent),
          ),
        ),
        SizedBox(height: 12.h),
        // One label for the band; the scrolling copies stay silent.
        Semantics(
          label: games
              .map((g) => g.title)
              .where((t) => t.isNotEmpty)
              .join(', '),
          child: ExcludeSemantics(
            child: MarqueeBand(
              items: [
                for (final game in games)
                  AppNetworkImage(
                    imageUrl: game.image,
                    width: _kGameBoxWidth.w,
                    height: _kGameBoxHeight.h,
                    fit: BoxFit.contain,
                    placeholder: loading,
                    errorWidget: failed,
                  ),
              ],
              backgroundColor: p.actionPrimaryBg,
              // Taller band than the text marquees (logos, not a text line).
              contentHeight: _kBandContentHeight,
              verticalPadding: _kBandVerticalPadding,
              itemHorizontalPadding: 22,
              rotationDegrees: _kBandRotationDegrees,
            ),
          ),
        ),
        SizedBox(height: 22.h),
      ],
    );
  }
}

/// Title and tilted band blocks in one shimmer sweep, same footprint as the
/// loaded strip.
class _FeaturedGamesSkeleton extends StatelessWidget {
  const _FeaturedGamesSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppShimmer(
          child: Column(
            children: [
              ShimmerBlock(
                width: 130,
                height: 14,
                borderRadius: context.eventRadii.px(EventRadiusToken.sm),
              ),
              SizedBox(height: 12.h),
              Transform.rotate(
                angle: _kBandRotationDegrees * math.pi / 180,
                child: const ShimmerBlock(
                  width: double.infinity,
                  height: _kBandContentHeight + 2 * _kBandVerticalPadding,
                  borderRadius: 0,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 22.h),
      ],
    );
  }
}
