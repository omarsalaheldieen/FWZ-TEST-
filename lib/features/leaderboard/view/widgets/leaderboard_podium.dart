import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/leaderboard/leaderboard_model.dart';
import 'package:fwz/features/leaderboard/model/leaderboard_format.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Full-page podium: rank 1 in lime at the center, ranks 2 and 3 in purple;
/// each block shows the score, then the name.
class LeaderboardPodium extends StatelessWidget {
  final List<LeaderboardEntryModel> items;
  const LeaderboardPodium({super.key, required this.items});

  LeaderboardEntryModel? _byRank(int rank) {
    for (final e in items) {
      if (e.rank == rank) return e;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: _PodiumColumn(
              entry: _byRank(2),
              rank: 2,
              accent: p.actionSecondaryFg,
              tint: p.bgSecondarySubtle,
              blockBorder: p.actionSecondaryBorder,
              scoreColor: p.textPrimary,
              blockHeight: 72,
              avatarSize: 54,
            ),
          ),
          SizedBox(width: 6.w),
          Expanded(
            child: _PodiumColumn(
              entry: _byRank(1),
              rank: 1,
              accent: p.actionPrimaryBg,
              tint: p.bgPrimarySubtle,
              blockBorder: p.actionPrimaryBg,
              scoreColor: p.textAccent,
              blockHeight: 100,
              avatarSize: 64,
              isWinner: true,
            ),
          ),
          SizedBox(width: 6.w),
          Expanded(
            child: _PodiumColumn(
              entry: _byRank(3),
              rank: 3,
              accent: p.statusDangerFg,
              tint: p.statusDangerBg,
              blockBorder: p.statusDangerBorder,
              scoreColor: p.statusDangerFg,
              blockHeight: 64,
              avatarSize: 54,
            ),
          ),
        ],
      ),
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
