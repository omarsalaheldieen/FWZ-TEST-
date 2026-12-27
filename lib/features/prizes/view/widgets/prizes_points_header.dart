import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/prizes/view/widgets/prizes_ui.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// "Available points" card: the spendable balance (redemption context)
/// and the user's ticket tier pill.
class PrizesPointsHeader extends StatelessWidget {
  final int balance;
  final String? ticketTypeTitle;

  /// Tier icon color from the redemption context; null uses the default.
  final Color? ticketIconColor;

  const PrizesPointsHeader({
    super.key,
    required this.balance,
    this.ticketTypeTitle,
    this.ticketIconColor,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: p.bgSurface,
        borderRadius: context.eventRadii.xl,
        border: Border.all(color: p.borderDefault),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.prizesAvailablePoints.toUpperCase(),
                  style: prizesKicker(context),
                ),
                SizedBox(height: 4.h),
                PrizePoints(
                  points: balance,
                  // Nothing to spend reads muted
                  muted: balance <= 0,
                  headline: true,
                  size: 32,
                  boltSize: 28,
                ),
              ],
            ),
          ),
          if (ticketTypeTitle != null && ticketTypeTitle!.isNotEmpty)
            _TierPill(title: ticketTypeTitle!, iconColor: ticketIconColor),
        ],
      ),
    );
  }
}

class _TierPill extends StatelessWidget {
  final String title;

  /// Tier color from the response; null falls back to the primary text.
  final Color? iconColor;

  const _TierPill({required this.title, this.iconColor});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: p.bgSurfaceRaised,
        borderRadius: context.eventRadii.full,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(
            PhosphorIconsFill.ticket,
            size: 12.r,
            color: iconColor ?? p.textPrimary,
          ),
          SizedBox(width: 4.w),
          Text(
            title.toUpperCase(),
            style: prizesPillLabel(context, p.textPrimary),
          ),
        ],
      ),
    );
  }
}

// Notice banners
/// Info banner ("points reset after the event day").
class PrizesInfoBanner extends StatelessWidget {
  final String message;

  const PrizesInfoBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return PrizesInlineAlert(tone: PrizesAlertTone.info, message: message);
  }
}

/// Warning banner (e.g. "Not enough points").
class PrizesWarningBanner extends StatelessWidget {
  final String message;

  const PrizesWarningBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return PrizesInlineAlert(tone: PrizesAlertTone.warning, message: message);
  }
}
