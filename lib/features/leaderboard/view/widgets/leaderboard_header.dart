import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/leaderboard/model/leaderboard_format.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// LeaderboardPage header: back arrow, title and "Updated Xm ago".
class LeaderboardHeader extends StatelessWidget {
  final bool hasData;

  /// Last board refresh, for "Updated Xm ago"; null hides the label.
  final DateTime? lastUpdatedAt;

  const LeaderboardHeader({
    super.key,
    required this.hasData,
    this.lastUpdatedAt,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 35.r,
              height: 35.r,
              decoration: BoxDecoration(
                borderRadius: context.eventRadii.full,
                border: Border.all(
                  color: context.eventColors.borderStrong,
                  width: 1.5,
                ),
              ),
              child: PhosphorIcon(
                PhosphorIconsBold.arrowLeft,
                size: 20.r,
                color: context.eventColors.textPrimary,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              l10n.leaderboardTitle,
              style: context.eventText
                  .style(EventTextKind.displayMd)
                  .copyWith(color: context.eventColors.textPrimary),
            ),
          ),
          if (hasData && lastUpdatedAt != null)
            Text(
              formatLeaderboardUpdatedLabel(l10n, lastUpdatedAt) ?? '',
              textAlign: TextAlign.end,
              style: context.eventText
                  .style(EventTextKind.bodySm)
                  .copyWith(color: context.eventColors.textSecondary),
            ),
        ],
      ),
    );
  }
}
