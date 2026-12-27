import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/app/providers/quests_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/home/model/home_section_flags.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/coming_soon_blur.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/home_section_title.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Home Active Quest card: real quest progress from QuestsProvider and an
/// "Open Quests" button.
class ActiveQuestCard extends StatefulWidget {
  final VoidCallback onOpenMapAndQuests;
  final bool isLoading;

  /// Renders the card blurred with a "Coming Soon" badge (ComingSoonBlur).
  final bool comingSoon;

  const ActiveQuestCard({
    super.key,
    required this.onOpenMapAndQuests,
    this.isLoading = false,
    this.comingSoon = !HomeSectionFlags.activeQuestLive,
  });

  // Unused placeholder level; the LVL pill isn't shown.
  static const int _level = 12;

  @override
  State<ActiveQuestCard> createState() => _ActiveQuestCardState();
}

class _ActiveQuestCardState extends State<ActiveQuestCard> {
  @override
  void initState() {
    super.initState();
    // Fallback load, once per mount; no-op if already loaded.
    if (!widget.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        QuestsProvider.instance.load();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    // Watched so the progress repaints on claims and refreshes.
    final questsProvider = context.watch<QuestsProvider>();
    final finished = questsProvider.finishedQuests.length;
    final total = questsProvider.quests.length + finished;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: widget.isLoading
              ? ShimmerBox(
                  width: 140.w,
                  height: 26.h,
                  borderRadius: context.eventRadius.sm,
                )
              : HomeSectionTitle(l10n.homeActiveQuest),
        ),
        SizedBox(height: 14.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: widget.isLoading
              ? ShimmerBox(
                  width: double.infinity,
                  height: 265.h,
                  borderRadius: context.eventRadius.xl,
                )
              : ComingSoonBlur(
                  live: !widget.comingSoon,
                  sigma: 7,
                  child: _QuestCardBody(
                    isDark: isDark,
                    l10n: l10n,
                    finished: finished,
                    total: total,
                    onOpenMapAndQuests: widget.onOpenMapAndQuests,
                  ),
                ),
        ),
      ],
    );
  }
}

class _QuestCardBody extends StatelessWidget {
  final bool isDark;
  final AppLocalizations l10n;
  final int finished;
  final int total;
  final VoidCallback onOpenMapAndQuests;

  const _QuestCardBody({
    required this.isDark,
    required this.l10n,
    required this.finished,
    required this.total,
    required this.onOpenMapAndQuests,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    // Brand as fills (outline, tint, glow, bar, CTA); text/accent as text.
    final brand = p.actionPrimaryBg;
    final accentText = p.textAccent;
    // 0/0 (no quests) reads as an empty track.
    final progressFraction = total > 0 ? finished / total : 0.0;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: context.eventRadii.xl,
        border: Border.all(color: p.borderFocus, width: 1),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [p.bgSurfaceRaised, p.bgSurface],
        ),
      ),
      child: Stack(
        children: [
          // Primary radial glow, top-right
          Positioned(
            top: -50.h,
            right: -50.w,
            child: Container(
              width: 160.r,
              height: 160.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    brand.withValues(alpha: 0.20),
                    brand.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        l10n.homeQuestTitle,
                        style: context.eventText.style(EventTextKind.displaySm).copyWith(color: accentText),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 14.h),

                // Progress labels
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.homeQuestProgress,
                      style: context.eventText.style(EventTextKind.metaMedium).copyWith(color: p.textTertiary),
                    ),
                    Text(
                      '$finished / $total ${l10n.homeQuestProgressLabel}',
                      style: context.eventText.style(EventTextKind.labelMd).copyWith(color: accentText),
                    ),
                  ],
                ),

                SizedBox(height: 8.h),

                // Progress bar
                ClipRRect(
                  borderRadius: context.eventRadii.full,
                  child: SizedBox(
                    height: 9.h,
                    child: Stack(
                      children: [
                        Container(color: p.borderDefault),
                        FractionallySizedBox(
                          widthFactor: progressFraction,
                          child: Container(color: brand),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20.h),

                // CTA
                GestureDetector(
                  onTap: onOpenMapAndQuests,
                  child: Container(
                    height: 52.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: brand,
                      borderRadius: context.eventRadii.md,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l10n.homeOpenMapQuests,
                          style: context.eventText.style(EventTextKind.bodySm).copyWith(color: p.textOnPrimary),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
