import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/fwz_theme.dart';
import 'package:fwz/data/models/event/event_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// One event on Select Event: date tile, title, venue and a Live / Upcoming
/// pill. [isSelected] outlines the event the staff member already manages.
class StaffEventCard extends StatefulWidget {
  final EventModel event;
  final bool isSelected;
  final VoidCallback onTap;

  const StaffEventCard({
    super.key,
    required this.event,
    required this.onTap,
    this.isSelected = false,
  });

  @override
  State<StaffEventCard> createState() => _StaffEventCardState();
}

class _StaffEventCardState extends State<StaffEventCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final event = widget.event;

    final day = event.currentOrNextDay(DateTime.now());
    final date = day?.dateTime ?? event.startsOn;
    final venue = day?.venue?.name ?? event.venueName;
    final isLive = event.isOngoing;
    // Accent as text/icon (deeper green in light mode).
    final accentInk = theme.colorScheme.primary;
    final statusColor = isLive ? accentInk : colors.highlight;

    return AnimatedScale(
      scale: _pressed ? 0.97 : 1,
      duration: const Duration(milliseconds: 130),
      curve: Curves.easeOut,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        child: AnimatedContainer(
          duration: FwzMotion.dots,
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: colors.background,
            borderRadius: BorderRadius.circular(FwzRadius.tile.r),
            border: Border.all(
              color: widget.isSelected ? colors.accent : colors.border,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              _DateTile(date: date, locale: locale, accentInk: accentInk),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        height: 1.25,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Icon(
                          PhosphorIconsRegular.mapPin,
                          size: 14.r,
                          color: colors.hint,
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Text(
                            venue,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.inkMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    _StatusPill(
                      label: isLive
                          ? l10n.staffSelectEventStatusLive
                          : l10n.staffSelectEventStatusUpcoming,
                      color: statusColor,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 10.w),
              Icon(
                widget.isSelected
                    ? PhosphorIconsFill.checkCircle
                    : Directionality.of(context) == TextDirection.rtl
                    ? PhosphorIconsBold.arrowLeft
                    : PhosphorIconsBold.arrowRight,
                size: widget.isSelected ? 20.r : 16.r,
                color: widget.isSelected ? accentInk : colors.inkMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 56×64 tile: day number over the short month.
class _DateTile extends StatelessWidget {
  final DateTime? date;
  final String locale;
  final Color accentInk;

  const _DateTile({
    required this.date,
    required this.locale,
    required this.accentInk,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final d = date;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Container(
      width: 56.r,
      height: 64.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(FwzRadius.button.r),
        border: Border.all(color: colors.accent.withValues(alpha: 0.35)),
      ),
      child: d == null
          ? Icon(PhosphorIconsBold.calendarBlank, size: 22.r, color: accentInk)
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormat('d', locale).format(d),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w900,
                    color: accentInk,
                    height: 1.1,
                  ),
                ),
                Text(
                  FwzText.upper(DateFormat('MMM', locale).format(d)),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: isRtl ? 0 : 1,
                    color: colors.inkMuted,
                  ),
                ),
              ],
            ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6.r,
            height: 6.r,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: 5.w),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
