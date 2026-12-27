import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/home/model/home_content_model.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/marquee_band.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Whole-block tilt, same as the Featured Games band.
const double _kBandsRotationDegrees = -1.37;

/// Fixed logo height; width follows each logo's aspect ratio, so gaps stay
/// even.
const double _kLogoHeight = 50;

/// Caps very wide logos so one sponsor can't dominate the strip.
const double _kLogoMaxWidth = 150;

/// "Made Possible By" title over a tilted marquee of sponsor logos for the
/// current theme; hidden when no sponsor has a logo.
class SponsorsSection extends StatelessWidget {
  final List<Sponsor> sponsors;
  final bool isLoading;

  const SponsorsSection({
    super.key,
    required this.sponsors,
    this.isLoading = false,
  });

  /// Logo widgets for [urlSelector]; sponsors without that variant are skipped.
  List<Widget> _logoItems(String? Function(Sponsor) urlSelector) {
    return sponsors
        .map(urlSelector)
        .whereType<String>()
        .map(
          (url) => ConstrainedBox(
            constraints: BoxConstraints(maxWidth: _kLogoMaxWidth.w),
            child: AppNetworkImage(
              imageUrl: url,
              height: _kLogoHeight.h,
              fit: BoxFit.contain,
              errorWidget: const SizedBox.shrink(),
            ),
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;

    if (isLoading) {
      return Column(
        children: [
          ShimmerBox(
            width: 130.w,
            height: 14.h,
            borderRadius: context.eventRadius.sm,
          ),
          SizedBox(height: 12.h),
          ShimmerBox(width: double.infinity, height: 56.h, borderRadius: 0),
        ],
      );
    }

    if (sponsors.isEmpty) return const SizedBox.shrink();

    // Theme-matching variant first, the other only if none have it.
    var logos = isDark
        ? _logoItems((s) => s.logoDarkUrl)
        : _logoItems((s) => s.logoLightUrl);
    if (logos.isEmpty) {
      logos = isDark
          ? _logoItems((s) => s.logoLightUrl)
          : _logoItems((s) => s.logoDarkUrl);
    }
    if (logos.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        // Title, centered
        Text(
          l10n.homeSponsorsMadeBy,
          textAlign: TextAlign.center,
          style: context.eventText.style(EventTextKind.badgeWide).copyWith(color: p.textAccent),
        ),
        SizedBox(height: 12.h),

        // Tilted logo band
        Transform.rotate(
          angle: _kBandsRotationDegrees * math.pi / 180,
          child: MarqueeBand(
            items: logos,
            backgroundColor: p.bgSurface,
            reverse: true,
            verticalPadding: 5,
            itemHorizontalPadding: 30,
            contentHeight: 80,
          ),
        ),
      ],
    );
  }
}
