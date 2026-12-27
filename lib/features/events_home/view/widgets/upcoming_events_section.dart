import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/fwz_colors.dart';
import 'package:fwz/core/theme/fwz_theme.dart';
import 'package:fwz/data/models/event/event_model.dart';
import 'package:fwz/features/events_home/view/widgets/fwz_v2_primitives.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// "Upcoming Events": ticket-stub rows with a See all / Show less toggle.
class UpcomingEventsSection extends StatelessWidget {
  final List<EventModel> events;
  final bool canExpand;
  final bool expanded;
  final VoidCallback onToggle;
  final ValueChanged<EventModel> onOpen;
  final ValueChanged<EventModel> onGetTickets;

  const UpcomingEventsSection({
    super.key,
    required this.events,
    required this.canExpand,
    required this.expanded,
    required this.onToggle,
    required this.onOpen,
    required this.onGetTickets,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = FwzPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FwzV2SectionHeader(
          title: l10n.eventsHomeUpcomingTitle,
          actionLabel: canExpand
              ? (expanded ? l10n.eventsHomeShowLess : l10n.eventsHomeSeeAll)
              : null,
          onAction: onToggle,
        ),
        SizedBox(height: 12.h),
        if (events.isEmpty)
          FwzRoundedBox(
            radius: FwzRadius.tile,
            color: palette.surface,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
              child: Text(
                l10n.eventsHomeNoUpcoming,
                style: FwzText.text(
                  context,
                  size: 13,
                  color: palette.inkAlpha(0.65),
                ),
              ),
            ),
          )
        else
          AnimatedSize(
            duration: FwzMotion.accordionBody,
            curve: FwzMotion.standard,
            alignment: Alignment.topCenter,
            child: Column(
              children: [
                for (var i = 0; i < events.length; i++) ...[
                  if (i > 0) SizedBox(height: 12.h),
                  // Announced events are a teaser: no details, no tap.
                  if (events[i].isAnnounced)
                    _AnnouncedEventTile(event: events[i])
                  else
                    UpcomingEventTile(
                      event: events[i],
                      onTap: () => onOpen(events[i]),
                      onGetTickets: () => onGetTickets(events[i]),
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class UpcomingEventTile extends StatelessWidget {
  final EventModel event;
  final VoidCallback onTap;
  final VoidCallback onGetTickets;

  const UpcomingEventTile({
    super.key,
    required this.event,
    required this.onTap,
    required this.onGetTickets,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = FwzPalette.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final start = event.startsOn;
    final dated = start != null;

    final Color stubBg;
    final Color stubInk;
    if (!dated) {
      stubBg = palette.surface2;
      stubInk = palette.inkAlpha(0.7);
    } else if (event.isOngoing) {
      stubBg = FwzColors.pink;
      stubInk = Colors.white;
    } else {
      stubBg = FwzColors.green;
      stubInk = FwzColors.deep;
    }

    final location = event.defaultVenue?.name ?? l10n.eventsHomeVenueTba;
    final bookable = event.isBookable;

    return Semantics(
      button: true,
      label: event.title,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: FwzRoundedBox(
          radius: FwzRadius.tile,
          color: palette.surface,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Date stub
                Container(
                  width: 64.w,
                  color: stubBg,
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: start == null
                      ? _LockedDate(color: stubInk)
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              FwzText.upper(
                                DateFormat.MMM(locale).format(start),
                              ),
                              style: FwzText.text(
                                context,
                                size: 11,
                                weight: FontWeight.w700,
                                letterSpacing: 1,
                                color: stubInk,
                              ),
                            ),
                            Text(
                              start.day.toString().padLeft(2, '0'),
                              style: FwzText.heading(
                                context,
                                size: 24,
                                italic: false,
                                height: 1,
                                color: stubInk,
                              ),
                            ),
                          ],
                        ),
                ),
                // Perforation: dashes in the card color over the stub
                SizedBox(
                  width: 2,
                  child: ColoredBox(
                    color: stubBg,
                    child: CustomPaint(
                      painter: _DashedLinePainter(color: palette.surface),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 12.h,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: FwzText.heading(
                            context,
                            size: 16,
                            italic: false,
                            color: palette.ink,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FwzText.text(
                            context,
                            size: 12,
                            color: palette.inkAlpha(0.65),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.only(end: 12.w),
                  child: Center(
                    child: bookable
                        ? fwzActionButton(
                            context,
                            label: l10n.eventsHomeGetTickets,
                            onPressed: onGetTickets,
                            height: 36,
                            fontSize: 12,
                            letterSpacing: 0.5,
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            shrinkWrap: true,
                          )
                        : fwzActionButton(
                            context,
                            label: l10n.eventsHomeCtaView,
                            icon: Icons.chevron_right,
                            iconLeading: false,
                            onPressed: onTap,
                            background: palette.surface2,
                            foreground: palette.accentInk,
                            height: 36,
                            fontSize: 12,
                            letterSpacing: 0.5,
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            shrinkWrap: true,
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Coming-soon teaser for an ANNOUNCED event: title and "Venue TBA", no
/// dates, not tappable.
class _AnnouncedEventTile extends StatelessWidget {
  final EventModel event;

  const _AnnouncedEventTile({required this.event});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = FwzPalette.of(context);
    return Semantics(
      label: '${event.title}, ${l10n.eventsHomeTagComingSoon}',
      child: FwzRoundedBox(
        radius: FwzRadius.tile,
        color: palette.surface,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 64.w,
                color: palette.surface2,
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: _LockedDate(color: palette.inkAlpha(0.7)),
              ),
              SizedBox(
                width: 2,
                child: ColoredBox(
                  color: palette.surface2,
                  child: CustomPaint(
                    painter: _DashedLinePainter(color: palette.surface),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 12.h,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: FwzText.heading(
                          context,
                          size: 16,
                          italic: false,
                          color: palette.ink,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      // The venue stays hidden until the event is published.
                      Text(
                        l10n.eventsHomeVenueTba,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FwzText.text(
                          context,
                          size: 12,
                          color: palette.inkAlpha(0.65),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.only(end: 12.w),
                child: Center(
                  // A badge, not a button: announced events don't open.
                  child: SizedBox(
                    height: 36.h,
                    child: FwzRoundedBox(
                      radius: FwzRadius.button,
                      color: palette.surface2,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            FwzText.upper(l10n.eventsHomeTagComingSoon),
                            style: FwzText.heading(
                              context,
                              size: 12,
                              letterSpacing: 0.5,
                              color: palette.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stub content while the event has no date: "DATE", a lock, "SOON".
class _LockedDate extends StatelessWidget {
  final Color color;

  const _LockedDate({required this.color});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          FwzText.upper(l10n.eventsHomeStubDate),
          style: FwzText.heading(
            context,
            size: 11,
            letterSpacing: 1,
            weight: FontWeight.w700,
            color: color,
          ),
        ),
        Icon(Icons.lock, size: 32.r, color: color),
        Text(
          FwzText.upper(l10n.eventsHomeStubSoon),
          style: FwzText.text(
            context,
            size: 10,
            weight: FontWeight.w700,
            letterSpacing: 1,
            color: color,
          ),
        ),
      ],
    );
  }
}

/// Vertical 2px dashed line (CSS `border: 2px dashed`).
class _DashedLinePainter extends CustomPainter {
  final Color color;

  _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.width;
    const dash = 6.0, gap = 4.0;
    final x = size.width / 2;
    for (double y = 0; y < size.height; y += dash + gap) {
      canvas.drawLine(Offset(x, y), Offset(x, y + dash), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter old) => old.color != color;
}
