import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/leaderboard/leaderboard_model.dart';
import 'package:fwz/features/leaderboard/model/leaderboard_format.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Ranked rows (4+) as a lazy sliver: lime tint for 4-10, purple after,
/// and a solid lime highlight for the user's own row.
class LeaderboardRankedRowsSliver extends StatelessWidget {
  final List<LeaderboardEntryModel> items;
  final LeaderboardMeModel? me;

  const LeaderboardRankedRowsSliver({
    super.key,
    required this.items,
    required this.me,
  });

  @override
  Widget build(BuildContext context) {
    final rest = items.where((e) => e.rank > 3).toList();

    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      sliver: SliverList.builder(
        itemCount: rest.length,
        itemBuilder: (context, index) {
          final entry = rest[index];
          // TBD rows have ranks too; never highlight one as "me".
          final isMe =
              !entry.isPlaceholder &&
              me != null &&
              me!.isRanked &&
              me!.rank == entry.rank;
          return Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: _LeaderboardRow(entry: entry, isMe: isMe),
          );
        },
      ),
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  final LeaderboardEntryModel entry;
  final bool isMe;

  const _LeaderboardRow({required this.entry, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;

    final Color bg;
    final Color border;
    final Color rankColor;
    final Color nameColor;
    final Color pointsColor;
    final Color avatarRing;

    // Every row the same; the user's own row tinted orange
    if (isMe) {
      bg = p.bgPrimarySubtle;
      border = p.borderFocus;
      rankColor = p.textAccent;
      nameColor = p.textPrimary;
      pointsColor = p.textAccent;
      avatarRing = p.borderFocus;
    } else {
      bg = p.bgSurface;
      border = p.borderSubtle;
      rankColor = p.textPrimary;
      nameColor = p.textPrimary;
      pointsColor = p.textAccent;
      avatarRing = p.borderSubtle;
    }

    return Container(
      // Vertical padding offsets the border width (4 vs 1) so all rows match.
      padding: EdgeInsets.symmetric(
        horizontal: 17.w,
        vertical: isMe ? 10.h : 13.h,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: context.eventRadii.xl,
        border: Border.all(color: border, width: isMe ? 4 : 1),
        boxShadow: isMe
            ? [BoxShadow(color: p.actionPrimaryBg.withValues(alpha: 0.4), blurRadius: 4)]
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 26.w,
            child: Text(
              '${entry.rank}',
              style: context.eventText.style(EventTextKind.labelLg).copyWith(color: rankColor),
            ),
          ),
          Container(
            width: 34.r,
            height: 34.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: avatarRing),
            ),
            child: entry.isPlaceholder
                ? Icon(PhosphorIconsBold.user, size: 16.r, color: p.textTertiary)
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
              entry.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.eventText.style(EventTextKind.labelLg).copyWith(color: nameColor),
            ),
          ),
          if (!entry.isPlaceholder)
            Text(
              formatLeaderboardPoints(entry.points),
              style: context.eventText.style(EventTextKind.labelMd).copyWith(color: pointsColor),
            ),
        ],
      ),
    );
  }
}
