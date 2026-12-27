import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/leaderboard/leaderboard_model.dart';
import 'package:fwz/features/leaderboard/model/leaderboard_format.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Pinned "You" card when the user is ranked outside the loaded rows.
class LeaderboardMeSummaryCard extends StatelessWidget {
  final LeaderboardMeModel me;
  const LeaderboardMeSummaryCard({super.key, required this.me});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.eventColors;

    return Container(
      // Vertical 10: offsets the 4px border so this card matches row height.
      padding: EdgeInsets.symmetric(horizontal: 17.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: p.bgPrimarySubtle,
        borderRadius: context.eventRadii.xl,
        border: Border.all(color: p.actionPrimaryBorder, width: 4),
        boxShadow: [BoxShadow(color: p.actionPrimaryBg.withValues(alpha: 0.4), blurRadius: 4)],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 26.w,
            child: Text(
              '${me.rank}',
              style: context.eventText.style(EventTextKind.labelLg).copyWith(color: p.textAccent),
            ),
          ),
          Container(
            width: 34.r,
            height: 34.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: p.actionPrimaryBorder),
            ),
            child: Icon(PhosphorIconsBold.user, size: 16.r, color: p.textTertiary),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Text(
              l10n.homeLeaderboardYou,
              style: context.eventText.style(EventTextKind.labelLg).copyWith(color: p.textPrimary),
            ),
          ),
          Text(
            formatLeaderboardPoints(me.points),
            style: context.eventText.style(EventTextKind.labelMd).copyWith(color: p.textAccent),
          ),
        ],
      ),
    );
  }
}
