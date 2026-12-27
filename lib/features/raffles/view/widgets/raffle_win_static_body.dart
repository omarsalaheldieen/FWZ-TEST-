import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/data/models/raffle/raffle_drawn_event.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Static raffle win screen: trophy, the server's win message, how it
/// works and the claim-info card. Fixed colours.
class RaffleWinStaticBody extends StatelessWidget {
  final RaffleDrawnEvent event;

  const RaffleWinStaticBody({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppSafeArea(
      child: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(32.w, 24.h, 32.w, 32.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 28.h),
                PhosphorIcon(
                  PhosphorIconsFill.trophy,
                  size: 100.r,
                  color: context.eventColors.actionPrimaryBg,
                ),
                SizedBox(height: 18.h),
                Text(
                  event.winScreenMessage.isNotEmpty
                      ? event.winScreenMessage
                      : l10n.raffleWinTitle,
                  textAlign: TextAlign.center,
                  style: context.eventText.style(EventTextKind.displayXl).copyWith(color: context.eventColors.textAccent),
                ),
                SizedBox(height: 5.h),
                Text(
                  l10n.raffleWinSubtitle,
                  textAlign: TextAlign.center,
                  style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: context.eventColors.textSecondary),
                ),
                SizedBox(height: 32.h),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l10n.raffleWinHowItWorks,
                    style: context.eventText.style(EventTextKind.badgeWide).copyWith(color: context.eventColors.textTertiary),
                  ),
                ),
                SizedBox(height: 8.h),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l10n.raffleWinHowItWorksBody,
                    style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: context.eventColors.textPrimary),
                  ),
                ),
                SizedBox(height: 24.h),
                const _ClaimInfoCard(),
              ],
            ),
          ),
          Positioned(
            top: 4.h,
            right: 0,
            child: _CloseButton(color: context.eventColors.textPrimary),
          ),
        ],
      ),
    );
  }
}

/// Claim-info card; fully static copy that never reads the event.
class _ClaimInfoCard extends StatelessWidget {
  const _ClaimInfoCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: context.eventColors.statusSuccessBg,
        borderRadius: context.eventRadii.xl,
        border: Border.all(color: context.eventColors.statusSuccessBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: context.eventColors.statusSuccessBg,
              borderRadius: context.eventRadii.md,
            ),
            child: Center(
              // Bold (outlined) check, not Fill
              child: PhosphorIcon(
                PhosphorIconsBold.checkCircle,
                size: 22.r,
                color: context.eventColors.statusSuccessFg,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.raffleWinClaimTitle,
                  style: context.eventText.style(EventTextKind.labelLg).copyWith(color: context.eventColors.textPrimary),
                ),
                SizedBox(height: 4.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '•  ',
                      style: context.eventText.style(EventTextKind.bodySmLoose).copyWith(color: context.eventColors.textPrimary.withValues(
                          alpha: 0.85,
                        )),
                    ),
                    Expanded(
                      child: Text(
                        l10n.raffleWinClaimSubtitle,
                        style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: context.eventColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  final Color color;

  const _CloseButton({required this.color});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => Navigator.of(context).maybePop(),
      icon: PhosphorIcon(PhosphorIconsBold.x, size: 22.r, color: color),
    );
  }
}
