import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_network_image.dart';
import 'package:fwz/common/layout/ticket_image_placeholder.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/core/utils/ticket_date_format.dart';
import 'package:fwz/data/models/ticket/user_ticket_model.dart';
import 'package:fwz/features/my_tickets/model/user_ticket_status_badge_model.dart';
import 'package:fwz/features/my_tickets/view/widgets/my_ticket_detail_sheet.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Owned ticket card: thumbnail, tier and title, acquisition and status
/// badges, date and a "View Details" button.
class MyTicketCardWidget extends StatelessWidget {
  final UserTicketModel ticket;

  /// For a switched ticket: true shows "Upgraded" (tier changed), false
  /// "Switched"; computed by MyTicketsViewModel.isTierUpgrade.
  final bool isUpgradeSwitch;

  /// Called after this ticket is successfully gifted away — lets the page
  /// refresh the list (the ticket moves out of the Active tab).
  final VoidCallback? onTransferred;

  const MyTicketCardWidget({
    super.key,
    required this.ticket,
    this.isUpgradeSwitch = true,
    this.onTransferred,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final info = ticket.ticket;
    final tierColor = info.ticketType.color;

    final c = context.appColors;
    final borderColor = context.eventColorOr((p) => p.borderDefault, fwz: () => c.panelBorder);
    final cardBg = context.eventColorOr((p) => p.bgSurface, fwz: () => c.panel);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        border: Border.all(color: borderColor, width: 1),
        borderRadius: context.eventRadii.or(EventRadiusToken.xxl, fwz: 24),
      ),
      clipBehavior: Clip.hardEdge,
      child: Padding(
        padding: EdgeInsets.all(8.r),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left: 100×100 image
            SizedBox(
              width: 100.r,
              height: 100.r,
              child: ClipRRect(
                borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _CoverImage(coverImage: info.logo),
                    if (ticket.isHistoryTab)
                      Container(color: StaticColors.black.withValues(alpha: 0.45)),
                  ],
                ),
              ),
            ),

            SizedBox(width: 8.w),

            // Right: content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                PhosphorIcon(
                                  PhosphorIconsFill.ticket,
                                  size: 16.r,
                                  color: tierColor,
                                ),
                                SizedBox(width: 6.w),
                                Flexible(
                                  child: Text(
                                    info.ticketType.title,
                                    style: context.eventText.or(EventTextKind.bodySm, fwz: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 12.sp,
                                      letterSpacing: 0,
                                      height: 1.3,
                                      fontWeight: FontWeight.w400,
                                    )),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              info.title,
                              style: context.eventText.or(EventTextKind.labelLg, fwz: theme.textTheme.titleSmall?.copyWith(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0,
                                height: 1.2,
                              )),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(width: 8.w),

                      // Badge stack: an acquisition badge (Gift, or
                      // Upgraded/Switched) and the status badge, except
                      // Active, which is redundant next to an acquisition one.
                      Builder(
                        builder: (context) {
                          final hasAcquisitionBadge =
                              ticket.isGifted || ticket.isSwitched;
                          final showStatusBadge =
                              !(hasAcquisitionBadge &&
                                  ticket.status == UserTicketStatus.confirmed);

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (ticket.isGifted) ...[
                                _TicketBadge(
                                  icon: PhosphorIconsBold.gift,
                                  label: AppLocalizations.of(
                                    context,
                                  )!.myTicketsBadgeGift,
                                  color: context.eventColorOr((p) => p.textAccent, fwz: () => context.appColors.brand),
                                ),
                                if (showStatusBadge) SizedBox(height: 6.h),
                              ] else if (ticket.isSwitched) ...[
                                _TicketBadge(
                                  icon:
                                      PhosphorIconsBold.arrowsCounterClockwise,
                                  label: isUpgradeSwitch
                                      ? AppLocalizations.of(
                                          context,
                                        )!.myTicketsUpgradedBadge
                                      : AppLocalizations.of(
                                          context,
                                        )!.myTicketsSwitchedBadge,
                                  color: context.eventColorOr((p) => p.statusInfoFg, fwz: () => context.appColors.info),
                                ),
                                if (showStatusBadge) SizedBox(height: 6.h),
                              ],
                              if (showStatusBadge)
                                _StatusBadge(status: ticket.status),
                            ],
                          );
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: 8.h),

                  _DateRow(
                    date: info.eventDay.date,
                    startTime: info.eventDay.startTime,
                    isDark: isDark,
                    theme: theme,
                  ),

                  SizedBox(height: 10.h),

                  _ViewDetailsButton(
                    isDark: isDark,
                    theme: theme,
                    ticketId: info.id,
                    userTicketId: ticket.id,
                    isTransferable: ticket.status == UserTicketStatus.confirmed,
                    isSwitched: ticket.isSwitched,
                    isGifted: ticket.isGifted,
                    onTransferred: onTransferred,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Cover image (the parent applies the history overlay)
class _CoverImage extends StatelessWidget {
  final String? coverImage; // already a full URL from model parse

  const _CoverImage({required this.coverImage});

  @override
  Widget build(BuildContext context) {
    return AppNetworkImage(
      imageUrl: coverImage,
      fit: BoxFit.cover,
      width: 100.r,
      height: 100.r,
      errorWidget: TicketImagePlaceholder(
        iconSize: 32.r,
        icon: PhosphorIconsFill.ticket,
      ),
    );
  }
}

/// Small rounded badge on the cover: icon and label in [color].
class _TicketBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _TicketBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: context.eventRadii.or(EventRadiusToken.full, fwz: 12),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(icon, size: 12.sp, color: color),
          SizedBox(width: 4.w),
          Text(
            label,
            style: context.eventText.or(EventTextKind.labelMd, fwz: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w900,
              color: color,
            ))?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

// Status badge, resolved by UserTicketStatus.badge
class _StatusBadge extends StatelessWidget {
  final UserTicketStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final cfg = status.badge(AppLocalizations.of(context)!, context.appColors);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: cfg.bg,
        borderRadius: context.eventRadii.or(EventRadiusToken.full, fwz: 12),
        border: Border.all(color: cfg.border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(cfg.icon, size: 12.r, color: cfg.fg),
          SizedBox(width: 4.w),
          Text(
            cfg.label,
            style: context.eventText.or(EventTextKind.labelMd, fwz: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w900,
              color: cfg.fg,
            ))?.copyWith(color: cfg.fg),
          ),
        ],
      ),
    );
  }
}

// Date row
class _DateRow extends StatelessWidget {
  final String date;
  final String startTime;
  final bool isDark;
  final ThemeData theme;

  const _DateRow({
    required this.date,
    required this.startTime,
    required this.isDark,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final subText = context.eventColorOr((p) => p.textSecondary, fwz: () => context.appColors.inkMuted);
    final dateStr = formatEventDateShort(date);
    final timeStr = formatEventTimeCompact(startTime);
    final display = timeStr.isEmpty ? dateStr : '$dateStr - $timeStr';

    return Row(
      children: [
        PhosphorIcon(
          PhosphorIconsBold.calendarCheck,
          size: 14.r,
          color: context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => context.appColors.accent),
        ),
        SizedBox(width: 6.w),
        Flexible(
          child: Text(
            display,
            style: context.eventText.or(EventTextKind.bodySm, fwz: theme.textTheme.bodySmall?.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              color: subText,
            ))?.copyWith(color: subText),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// View Details button
class _ViewDetailsButton extends StatelessWidget {
  final bool isDark;
  final ThemeData theme;
  final String ticketId;
  final String userTicketId;
  final bool isTransferable;
  final bool isSwitched;

  /// Received as a gift: the detail sheet hides its Gift row.
  final bool isGifted;
  final VoidCallback? onTransferred;

  const _ViewDetailsButton({
    required this.isDark,
    required this.theme,
    required this.ticketId,
    required this.userTicketId,
    required this.isTransferable,
    required this.isSwitched,
    required this.isGifted,
    this.onTransferred,
  });

  @override
  Widget build(BuildContext context) {
    final primary = context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => context.appColors.accent);
    final textColor = context.eventColorOr((p) => p.textPrimary, fwz: () => context.appColors.ink);

    return SizedBox(
      width: double.infinity,
      height: 32.h,
      child: OutlinedButton(
        onPressed: () => MyTicketDetailSheet.show(
          context,
          ticketId: ticketId,
          userTicketId: userTicketId,
          isTransferable: isTransferable,
          isSwitched: isSwitched,
          isGifted: isGifted,
          onTransferred: onTransferred,
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: primary, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 10),
          ),
          padding: EdgeInsets.zero,
        ),
        child: Text(
          AppLocalizations.of(context)!.ticketsViewDetails,
          style: context.eventText.or(EventTextKind.buttonSm, fwz: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
            color: textColor,
          )).copyWith(color: textColor),
        ),
      ),
    );
  }
}
