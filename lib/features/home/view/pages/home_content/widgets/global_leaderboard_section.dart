import 'dart:async';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/common/loading/shimmer_box.dart';
import 'package:fwz/core/app/providers/leaderboard_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/leaderboard/leaderboard_model.dart';
import 'package:fwz/features/home/model/home_section_flags.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/coming_soon_blur.dart';
import 'package:fwz/features/home/view/pages/home_content/widgets/home_section_title.dart';
import 'package:fwz/features/leaderboard/model/leaderboard_format.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Total teaser entries (podium + rows), padded with "TBD" placeholders when
/// the board is shorter, including when it's empty.
const int _kTeaserTotalTarget = 6;

/// Home leaderboard teaser (podium + three rows), kept live by the socket;
/// tapping opens LeaderboardPage.
class GlobalLeaderboardSection extends StatefulWidget {
  final bool isLoading;

  /// Renders the section blurred with a "Coming Soon" badge (ComingSoonBlur).
  final bool comingSoon;

  const GlobalLeaderboardSection({
    super.key,
    this.isLoading = false,
    this.comingSoon = !HomeSectionFlags.leaderboardLive,
  });

  @override
  State<GlobalLeaderboardSection> createState() =>
      _GlobalLeaderboardSectionState();
}

class _GlobalLeaderboardSectionState extends State<GlobalLeaderboardSection> {
  final _provider = LeaderboardProvider.instance;

  /// 30s tick so "Updated Xm ago" keeps advancing between updates.
  Timer? _tickTimer;

  @override
  void initState() {
    super.initState();
    // watch() is ref-counted, so it's safe alongside LeaderboardPage. load()
    // isn't gated on widget.isLoading (that's EventProvider's state).
    _provider.watch();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _provider.load();
    });
    _tickTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _provider.unwatch();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _GlobalLeaderboardSectionBody(
      isLoading: widget.isLoading,
      comingSoon: widget.comingSoon,
    );
  }
}

class _GlobalLeaderboardSectionBody extends StatelessWidget {
  final bool isLoading;
  final bool comingSoon;

  const _GlobalLeaderboardSectionBody({
    required this.isLoading,
    required this.comingSoon,
  });

  @override
  Widget build(BuildContext context) {
    final ink = context.eventColors.textPrimary;
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<LeaderboardProvider>();

    final sectionLoading = isLoading || !provider.hasData;
    final realItems = provider.items;
    // Null hides the label (nothing loaded yet).
    final updatedLabel = formatLeaderboardUpdatedLabel(
      l10n,
      provider.lastUpdatedAt,
    );
    // Padded to six entries when shorter; _teaserRows caps the rows.
    final items = padLeaderboardEntries(realItems, _kTeaserTotalTarget);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: sectionLoading
              ? ShimmerBox(
                  width: 190.w,
                  height: 26.h,
                  borderRadius: context.eventRadius.sm,
                )
              : GestureDetector(
                  onTap: () => context.push(AppRoutes.leaderboard),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: HomeSectionTitle(l10n.homeLeaderboardTitle),
                      ),
                      if (updatedLabel != null)
                        Padding(
                          padding: EdgeInsets.only(top: 4.h),
                          child: Text(
                            updatedLabel,
                            textAlign: TextAlign.end,
                            style: context.eventText
                                .style(EventTextKind.bodySm)
                                .copyWith(color: ink.withValues(alpha: 0.50)),
                          ),
                        ),
                    ],
                  ),
                ),
        ),
        SizedBox(height: 14.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: sectionLoading
              ? ShimmerBox(
                  width: double.infinity,
                  height: 260.h,
                  borderRadius: context.eventRadius.lg,
                )
              // An empty board renders "TBD" placeholders, not nothing.
              : ComingSoonBlur(
                  live: !comingSoon,
                  sigma: 4,
                  child: GestureDetector(
                    onTap: () => context.push(AppRoutes.leaderboard),
                    child: Column(
                      children: [
                        _Podium(items: items),
                        SizedBox(height: 10.h),
                        for (final e in _teaserRows(items)) ...[
                          _LeaderboardRow(
                            entry: e,
                            // TBD rows have ranks too; skip "(You)".
                            isYou:
                                !e.isPlaceholder &&
                                provider.me?.isRanked == true &&
                                provider.me!.rank == e.rank,
                          ),
                          SizedBox(height: 10.h),
                        ],
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  /// Rows past the podium: ranks 4-6 (the full board is on LeaderboardPage).
  static List<LeaderboardEntryModel> _teaserRows(
    List<LeaderboardEntryModel> items,
  ) {
    return items.where((e) => e.rank > 3 && e.rank <= 6).toList();
  }
}

// Podium (2nd / 1st / 3rd)
class _Podium extends StatelessWidget {
  final List<LeaderboardEntryModel> items;
  const _Podium({required this.items});

  LeaderboardEntryModel? _byRank(int rank) {
    for (final e in items) {
      if (e.rank == rank) return e;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: _PodiumColumn(
            entry: _byRank(2),
            accent: p.actionSecondaryFg,
            tint: p.bgSecondarySubtle,
            blockBorder: p.actionSecondaryBorder,
            scoreColor: p.textPrimary,
            blockHeight: 72,
            avatarSize: 54,
            rank: 2,
          ),
        ),
        SizedBox(width: 6.w),
        Expanded(
          child: _PodiumColumn(
            entry: _byRank(1),
            accent: p.actionPrimaryBg,
            tint: p.bgPrimarySubtle,
            // Focus-ring outline, accent score
            blockBorder: p.borderFocus,
            scoreColor: p.textAccent,
            blockHeight: 100,
            avatarSize: 64,
            rank: 1,
          ),
        ),
        SizedBox(width: 6.w),
        Expanded(
          child: _PodiumColumn(
            entry: _byRank(3),
            accent: p.statusDangerFg,
            tint: p.statusDangerBg,
            blockBorder: p.statusDangerBorder,
            scoreColor: p.statusDangerFg,
            blockHeight: 64,
            avatarSize: 54,
            rank: 3,
          ),
        ),
      ],
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  final LeaderboardEntryModel? entry;
  final int rank;

  /// Photo ring, rank badge and trophy.
  final Color accent;

  /// Podium block fill and outline.
  final Color tint;
  final Color blockBorder;
  final Color scoreColor;
  final double blockHeight;
  final double avatarSize;
  final bool isWinner;

  const _PodiumColumn({
    required this.entry,
    required this.rank,
    required this.accent,
    required this.tint,
    required this.blockBorder,
    required this.scoreColor,
    required this.blockHeight,
    required this.avatarSize,
    this.isWinner = false,
  });

  String get _pointsDisplay {
    // Placeholders show an em dash, not a misleading "0".
    final e = entry;
    if (e == null || e.isPlaceholder) return '\u2014';
    return formatLeaderboardPoints(e.points);
  }

  String get _nameDisplay => entry?.displayName ?? 'TBD';

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            if (isWinner)
              Positioned(
                top: -23,
                left: 0,
                right: 0,
                child: Center(
                  child: PhosphorIcon(
                    PhosphorIconsFill.trophy,
                    size: 20.r,
                    color: accent,
                  ),
                ),
              ),
            Container(
              width: avatarSize.r,
              height: avatarSize.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.bgSurfaceRaised,
                border: Border.all(color: accent, width: 3),
                boxShadow: isWinner
                    ? [
                        BoxShadow(
                          color: p.actionPrimaryBg.withValues(alpha: 0.4),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : null,
              ),
              child: ClipOval(
                child: entry == null || entry!.isPlaceholder
                    ? Icon(
                        PhosphorIconsBold.user,
                        size: (avatarSize * 0.5).r,
                        color: p.textTertiary,
                      )
                    : AppNetworkImage(
                        imageUrl: entry!.avatar,
                        fit: BoxFit.cover,
                        shape: BoxShape.circle,
                        errorWidget: Icon(
                          PhosphorIconsBold.user,
                          size: (avatarSize * 0.5).r,
                          color: p.textTertiary,
                        ),
                      ),
              ),
            ),
            Positioned(
              top: -6,
              right: -6,
              child: Container(
                width: (rank == 1 ? 24 : 22).r,
                height: (rank == 1 ? 24 : 22).r,
                decoration: BoxDecoration(
                  borderRadius: context.eventRadii.md,
                  color: accent,
                  border: Border.all(color: p.bgCanvas, width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$rank',
                  style: context.eventText
                      .style(EventTextKind.labelMd)
                      .copyWith(
                        color: switch (rank) {
                          1 => p.textOnPrimary,
                          2 => p.textOnSecondary,
                          _ => p.textOnStatus,
                        },
                      ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Container(
          height: blockHeight.h,
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          decoration: BoxDecoration(
            color: tint,
            borderRadius: context.eventRadii.top(EventRadiusToken.md),
            border: Border(
              top: BorderSide(color: blockBorder),
              left: BorderSide(color: blockBorder),
              right: BorderSide(color: blockBorder),
            ),
          ),
          // Score above name, both centered
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _pointsDisplay,
                textAlign: TextAlign.center,
                style: context.eventText
                    .style(EventTextKind.titleMd)
                    .copyWith(color: scoreColor),
              ),
              SizedBox(height: 4.h),
              Text(
                _nameDisplay,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: context.eventText
                    .style(EventTextKind.labelMd)
                    .copyWith(color: p.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// List rows
class _LeaderboardRow extends StatelessWidget {
  final LeaderboardEntryModel entry;
  final bool isYou;

  const _LeaderboardRow({required this.entry, required this.isYou});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final ink = p.textPrimary;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        // Every row the same; the user's own row tinted orange
        color: isYou ? p.bgPrimarySubtle : p.bgSurface,
        borderRadius: context.eventRadii.xl,
        border: Border.all(
          color: isYou ? p.actionPrimaryBorder : p.borderSubtle,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30.w,
            child: Text(
              '${entry.rank}',
              style: context.eventText
                  .style(EventTextKind.labelLg)
                  .copyWith(color: isYou ? p.textAccent : p.textPrimary),
            ),
          ),
          Container(
            width: 34.r,
            height: 34.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: p.bgSurfaceRaised,
              border: Border.all(
                color: isYou ? p.actionPrimaryBorder : p.borderSubtle,
                width: 1,
              ),
            ),
            child: entry.isPlaceholder
                ? Icon(
                    PhosphorIconsBold.user,
                    size: 16.r,
                    color: p.textTertiary,
                  )
                : ClipOval(
                    child: AppNetworkImage(
                      imageUrl: entry.avatar,
                      fit: BoxFit.cover,
                      shape: BoxShape.circle,
                      errorWidget: Icon(
                        PhosphorIconsBold.user,
                        size: 16.r,
                        color: p.textTertiary,
                      ),
                    ),
                  ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Text(
              isYou
                  ? '${entry.displayName} ${l10n.homeLeaderboardYou}'
                  : entry.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.eventText
                  .style(EventTextKind.labelLg)
                  .copyWith(color: ink),
            ),
          ),
          if (!entry.isPlaceholder)
            Text(
              _formatPoints(entry.points),
              style: context.eventText
                  .style(EventTextKind.labelMd)
                  .copyWith(color: p.textAccent),
            ),
        ],
      ),
    );
  }
}

String _formatPoints(int points) {
  if (points >= 1000) return '${(points / 1000).toStringAsFixed(1)}k';
  return '$points';
}
