import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_page_header.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/notifications/model/notification_card_model.dart';
import 'package:fwz/features/notifications/view/widgets/notif_icon_circle.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const int _kCollapsedLines = 3;

/// Renders a [NotificationCardModel]: icon, title, time, a 3-line body
/// and optional buttons. Unread cards are tinted and carry a dot.
class NotificationCardWidget extends StatefulWidget {
  const NotificationCardWidget({
    super.key,
    required this.model,
    required this.onTap,
    this.onViewOrder,
    this.onViewTicket,
    this.onViewActivation,
    this.onViewRaffle,
  });

  /// Built by NotificationsViewModel.
  final NotificationCardModel model;
  final VoidCallback onTap;

  /// Set for order targets: shows "View order details".
  final VoidCallback? onViewOrder;

  /// Set for TICKET/USER_TICKET targets: shows "View my ticket".
  final VoidCallback? onViewTicket;

  /// Set for ACTIVATION targets: shows "View activation".
  final VoidCallback? onViewActivation;

  /// Set for RAFFLE targets: shows "View raffle".
  final VoidCallback? onViewRaffle;

  @override
  State<NotificationCardWidget> createState() => _NotificationCardWidgetState();
}

class _NotificationCardWidgetState extends State<NotificationCardWidget> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final m = widget.model;
    final isAr = m.isArabicContent;
    final unread = !m.isRead;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final actions = <(String, VoidCallback)>[
      if (widget.onViewOrder != null)
        (l10n.notifViewOrder, widget.onViewOrder!),
      if (widget.onViewTicket != null)
        (l10n.notifViewTicket, widget.onViewTicket!),
      if (widget.onViewActivation != null)
        (l10n.notifViewActivation, widget.onViewActivation!),
      if (widget.onViewRaffle != null)
        (l10n.notifViewRaffle, widget.onViewRaffle!),
    ];

    final textAlign = isAr ? TextAlign.right : TextAlign.left;
    final textDir = isAr ? TextDirection.rtl : TextDirection.ltr;
    final contentAlign = isAr ? Alignment.centerRight : Alignment.centerLeft;

    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        // Horizontal only; the list owns vertical spacing.
        margin: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          color: unread ? m.tone.withValues(alpha: 0.14) : context.eventColorOr((p) => p.bgSurface, fwz: () => c.panel),
          borderRadius: BorderRadius.circular(appPanelRadius(context).r),
          border: Border.all(
            color: unread ? m.tone.withValues(alpha: 0.45) : context.eventColorOr((p) => p.borderDefault, fwz: () => c.panelBorder),
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: EdgeInsets.all(16.r),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NotifIconCircle(iconData: m.iconData, tone: m.tone),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: isAr
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                m.title,
                                textDirection: textDir,
                                textAlign: textAlign,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: context.eventText.or(EventTextKind.labelLg, fwz: theme.textTheme.titleSmall?.copyWith(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: isAr ? context.eventTheme.ar.bodyFont : null,
                                  height: 1.3,
                                  color: context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink),
                                ))?.copyWith(color: context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink)),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Padding(
                              padding: EdgeInsets.only(top: 2.h),
                              child: Text(
                                m.formattedTimestamp,
                                textDirection: TextDirection.ltr,
                                style: context.eventText.or(EventTextKind.metaMedium, fwz: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w600,
                                  height: 1.3,
                                  color: unread ? m.tone : context.eventColorOr((p) => p.textTertiary, fwz: () => c.hint),
                                ))?.copyWith(color: unread ? m.tone : context.eventColorOr((p) => p.textTertiary, fwz: () => c.hint)),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        Align(
                          alignment: contentAlign,
                          child: Text(
                            m.body,
                            textDirection: textDir,
                            textAlign: textAlign,
                            maxLines: _expanded ? null : _kCollapsedLines,
                            overflow: _expanded ? null : TextOverflow.ellipsis,
                            style: context.eventText.or(EventTextKind.bodySm, fwz: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 12.sp,
                              fontFamily: isAr ? context.eventTheme.ar.bodyFont : null,
                              height: 1.4,
                              color: context.eventColorOr((p) => p.textSecondary, fwz: () => c.inkMuted),
                            ))?.copyWith(color: context.eventColorOr((p) => p.textSecondary, fwz: () => c.inkMuted)),
                          ),
                        ),
                        Align(
                          alignment: contentAlign,
                          child: _ViewMoreButton(
                            body: m.body,
                            isArabic: isAr,
                            expanded: _expanded,
                            color: context.eventColorOr((p) => p.textAccent, fwz: () => c.brand),
                            onToggle: () =>
                                setState(() => _expanded = !_expanded),
                          ),
                        ),
                        if (actions.isNotEmpty) ...[
                          SizedBox(height: 10.h),
                          Align(
                            alignment: contentAlign,
                            child: Wrap(
                              spacing: 8.w,
                              runSpacing: 8.h,
                              children: [
                                for (final (label, onTap) in actions)
                                  _ActionPill(label: label, onTap: onTap),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Unread dot in the leading corner (app locale, not content).
            if (unread)
              Positioned(
                top: 8.r,
                left: isRtl ? null : 8.r,
                right: isRtl ? 8.r : null,
                child: Container(
                  width: 8.r,
                  height: 8.r,
                  decoration: BoxDecoration(
                    color: m.tone,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Filled accent action ("View order details", "View my ticket", ...).
class _ActionPill extends StatelessWidget {
  const _ActionPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 32.r,
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => c.accent),
          borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 12),
        ),
        child: Text(
          appButtonLabel(context, label),
          style: appButtonTextStyle(context, color: context.eventColorOr((p) => p.textOnPrimary, fwz: () => c.onAccent)),
        ),
      ),
    );
  }
}

/// "View more / View less" toggle, shown only when a TextPainter measure says
/// the body overflows [_kCollapsedLines].
class _ViewMoreButton extends StatelessWidget {
  const _ViewMoreButton({
    required this.body,
    required this.expanded,
    required this.color,
    required this.isArabic,
    required this.onToggle,
  });

  final String body;
  final bool expanded;
  final Color color;

  /// Measure with RTL + Cairo, like the body text.
  final bool isArabic;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    // Fast path: very short body never overflows
    if (body.length < 80) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        // Match the body Text's direction and font for an accurate measure.
        final tp = TextPainter(
          text: TextSpan(
            text: body,
            style: context.eventText.or(EventTextKind.bodySm, fwz: TextStyle(
              fontSize: 12.sp,
              height: 1.4,
              fontFamily: isArabic ? context.eventTheme.ar.bodyFont : null,
            )),
          ),
          maxLines: _kCollapsedLines,
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        )..layout(maxWidth: constraints.maxWidth);

        if (!tp.didExceedMaxLines) return const SizedBox.shrink();

        // The label follows the app, not the content language.
        return GestureDetector(
          onTap: onToggle,
          child: Padding(
            padding: EdgeInsets.only(top: 4.h),
            child: Text(
              expanded
                  ? AppLocalizations.of(context)!.notifViewLess
                  : AppLocalizations.of(context)!.notifViewMore,
              style: context.eventText.or(EventTextKind.labelMd, fwz: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: color,
                height: 1.3,
              ))?.copyWith(color: color),
            ),
          ),
        );
      },
    );
  }
}
