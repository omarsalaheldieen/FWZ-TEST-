import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/home/model/home_section_flags.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// "Highlights" section: badge, headline, a hero reel card and a 2x2 photo
/// grid. The play button shows only when [HomeSectionFlags.highlightsLive].
class HighlightsSection extends StatelessWidget {
  final bool isLoading;

  const HighlightsSection({super.key, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;

    if (isLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerBox(
              width: 90.w,
              height: 22.h,
              borderRadius: context.eventRadius.sm,
            ),
            SizedBox(height: 11.h),
            ShimmerBox(
              width: 250.w,
              height: 30.h,
              borderRadius: context.eventRadius.sm,
            ),
            SizedBox(height: 16.h),
            ShimmerBox(
              width: double.infinity,
              height: 228.h,
              borderRadius: context.eventRadius.lg,
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // "Highlights" pill
          Container(
            padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: p.actionPrimaryBg,
              borderRadius: context.eventRadii.sm,
            ),
            child: Text(
              l10n.homeHighlightsBadge,
              style: context.eventText
                  .style(EventTextKind.heroHeavySm)
                  .copyWith(color: p.textOnPrimary),
            ),
          ),
          SizedBox(height: 11.h),

          // Headline, uppercased in code so the ARB string stays sentence case.
          Text(
            l10n.homeHighlightsTitle.toUpperCase(),
            style: context.eventText
                .style(EventTextKind.displaySm)
                .copyWith(color: p.textPrimary),
          ),
          SizedBox(height: 16.h),

          // Hero reel card
          _MediaCard(
            height: 228,
            assetPath: 'assets/images/highlights/hightlight1.jpg',
            child: Stack(
              children: [
                // Wash keeps the "Main Arena" pill legible
                const Positioned.fill(
                  child: ColoredBox(color: MediaColors.scrim30),
                ),
                if (HomeSectionFlags.highlightsLive)
                  Center(
                    child: Container(
                      width: 62.r,
                      height: 62.r,
                      decoration: BoxDecoration(
                        borderRadius: context.eventRadii.full,
                        color: p.actionPrimaryBg,
                      ),
                      child: Center(
                        child: PhosphorIcon(
                          PhosphorIconsBold.play,
                          size: 30.r,
                          color: p.textOnPrimary,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: 12.w,
                  bottom: 12.h,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 11.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: p.actionPrimaryBg,
                      borderRadius: context.eventRadii.sm,
                    ),
                    child: Text(
                      l10n.homeHighlightsMainArena,
                      style: context.eventText
                          .style(EventTextKind.labelMd)
                          .copyWith(color: p.textOnPrimary),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 12.h),

          // 2x2 thumbnails
          Row(
            children: [
              Expanded(
                child: _MediaCard(
                  height: 108,
                  assetPath: 'assets/images/highlights/hightlight2.jpg',
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _MediaCard(
                  height: 108,
                  assetPath: 'assets/images/highlights/hightlight3.jpg',
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _MediaCard(
                  height: 108,
                  assetPath: 'assets/images/highlights/hightlight4.jpg',
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _MediaCard(
                  height: 108,
                  assetPath: 'assets/images/highlights/hightlight5.png',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Rounded highlight photo; falls back to a gradient if the asset fails.
class _MediaCard extends StatelessWidget {
  final double height;
  final String assetPath;
  final Widget? child;

  const _MediaCard({required this.height, required this.assetPath, this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height.h,
      clipBehavior: Clip.antiAlias,
      // Border in foregroundDecoration so it paints over the photo.
      decoration: BoxDecoration(borderRadius: context.eventRadii.lg),
      foregroundDecoration: BoxDecoration(
        borderRadius: context.eventRadii.lg,
        border: Border.all(color: context.eventColors.borderSubtle, width: 1),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            assetPath,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: context.eventColors.artGradient,
                ),
              ),
            ),
          ),
          ?child,
        ],
      ),
    );
  }
}
