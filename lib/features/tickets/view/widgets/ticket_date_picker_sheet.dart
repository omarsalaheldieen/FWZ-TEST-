import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/core/utils/ticket_date_format.dart';
import 'package:fwz/features/tickets/model/ticket_filter_models.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// "Pick a date" range picker sheet. Confirm and back pop this sheet before
/// calling back, since the callback reopens the filter sheet.
class TicketDatePickerSheet extends StatefulWidget {
  final TicketDateRange? initialRange;
  final void Function(TicketDateRange range) onConfirm;
  final VoidCallback onBack;

  const TicketDatePickerSheet({
    super.key,
    this.initialRange,
    required this.onConfirm,
    required this.onBack,
  });

  static Future<void> show({
    required BuildContext context,
    TicketDateRange? initialRange,
    required void Function(TicketDateRange range) onConfirm,
    required VoidCallback onBack,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TicketDatePickerSheet(
        initialRange: initialRange,
        onConfirm: onConfirm,
        onBack: onBack,
      ),
    );
  }

  @override
  State<TicketDatePickerSheet> createState() => _TicketDatePickerSheetState();
}

class _TicketDatePickerSheetState extends State<TicketDatePickerSheet> {
  late DateTime _viewMonth;
  DateTime? _from;
  DateTime? _to;

  EventPalette get _t => context.eventColors;
  Color get _darkText => _t.textPrimary;
  Color get _greyText => _t.textTertiary;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _viewMonth = DateTime(now.year, now.month);
    if (widget.initialRange != null) {
      _from = widget.initialRange!.from;
      _to = widget.initialRange!.to;
    }
  }

  void _onDayTap(DateTime day) {
    setState(() {
      if (_from == null || (_from != null && _to != null)) {
        _from = day;
        _to = null;
      } else {
        if (day.isBefore(_from!)) {
          _to = _from;
          _from = day;
        } else if (_sameDay(day, _from!)) {
          _to = day;
        } else {
          _to = day;
        }
      }
    });
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '—';
    return formatDateShort(dt);
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _monthLabel(DateTime dt) {
    return MaterialLocalizations.of(context).formatMonthYear(dt);
  }

  // Confirm: pop first; onConfirm reopens the filter sheet
  void _onConfirm() {
    final range = TicketDateRange(from: _from!, to: _to!);
    final onConfirm = widget.onConfirm; // capture before pop unmounts widget
    Navigator.of(context).pop(); // dismiss date picker first
    onConfirm(range); // then reopen filter sheet
  }

  // Back: same order
  void _onBack() {
    final onBack = widget.onBack; // capture before pop
    Navigator.of(context).pop();
    onBack();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final sheetBg = _t.bgCanvas;
    final canConfirm = _from != null && _to != null;

    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: sheetBg,
          borderRadius: context.eventRadii.top(EventRadiusToken.xxxl),
        ),
        child: AppSafeArea(
          pinnedButton: true,
          child: SingleChildScrollView(
            child: Padding(
              // Small gap; AppSafeArea adds the home-indicator inset
              padding: EdgeInsets.fromLTRB(32.w, 16.h, 32.w, 8.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 50.w,
                      height: 5.h,
                      decoration: BoxDecoration(
                        color: _t.bgSurfaceRaised,
                        borderRadius: context.eventRadii.full,
                      ),
                    ),
                  ),

                  SizedBox(height: 12.h),

                  // Header: ← back + title + × close
                  Row(
                    children: [
                      GestureDetector(
                        onTap: _onBack,
                        child: Container(
                          width: 28.r,
                          height: 28.r,
                          decoration: BoxDecoration(
                            borderRadius: context.eventRadii.full,
                            border: Border.all(
                              color: _t.borderStrong,
                              width: 1,
                            ),
                          ),
                          child: Center(
                            child: PhosphorIcon(
                              PhosphorIconsBold.arrowLeft,
                              size: 14.r,
                              color: _t.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)!.ticketsPickDate,
                          style: context.eventText
                              .style(EventTextKind.displayMd)
                              .copyWith(color: _darkText),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 28.r,
                          height: 28.r,
                          decoration: BoxDecoration(
                            borderRadius: context.eventRadii.full,
                            border: Border.all(color: _greyText, width: 1),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.close,
                              size: 14.r,
                              color: _greyText,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 12.h),

                  // Calendar container
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: context.eventRadii.lg,
                      border: Border.all(
                        color: context.eventColors.borderDefault,
                        width: 1,
                      ),
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: Column(
                      children: [
                        // Month navigation
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 10.h,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              GestureDetector(
                                onTap: () => setState(
                                  () => _viewMonth = DateTime(
                                    _viewMonth.year,
                                    _viewMonth.month - 1,
                                  ),
                                ),
                                child: PhosphorIcon(
                                  PhosphorIconsBold.caretLeft,
                                  size: 18.r,
                                  color: _darkText,
                                ),
                              ),
                              Text(
                                _monthLabel(_viewMonth),
                                style: context.eventText
                                    .style(EventTextKind.labelLg)
                                    .copyWith(color: _darkText),
                              ),
                              GestureDetector(
                                onTap: () => setState(
                                  () => _viewMonth = DateTime(
                                    _viewMonth.year,
                                    _viewMonth.month + 1,
                                  ),
                                ),
                                child: PhosphorIcon(
                                  PhosphorIconsBold.caretRight,
                                  size: 18.r,
                                  color: _darkText,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Weekday headers
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          child: Row(
                            children: ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su']
                                .map(
                                  (d) => Expanded(
                                    child: Center(
                                      child: Text(
                                        d,
                                        style: context.eventText
                                            .style(EventTextKind.metaMedium)
                                            .copyWith(color: _greyText),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),

                        SizedBox(height: 4.h),

                        // Calendar grid
                        Padding(
                          padding: EdgeInsets.fromLTRB(4.w, 0, 4.w, 12.h),
                          child: _CalendarGrid(
                            viewMonth: _viewMonth,
                            from: _from,
                            to: _to,
                            onDayTap: _onDayTap,
                            isDark: isDark,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 8.h),

                  // Range summary (FROM → TO pills)
                  Container(
                    decoration: BoxDecoration(
                      color: _t.bgSurface,
                      borderRadius: context.eventRadii.md,
                    ),
                    padding: EdgeInsets.all(16.r),
                    child: Row(
                      children: [
                        // FROM pill
                        Expanded(
                          child: Container(
                            height: 56.h,
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              color: _t.bgSurfaceRaised,
                              borderRadius: context.eventRadii.md,
                              border: Border.all(
                                color: _t.borderFocus,
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  AppLocalizations.of(
                                    context,
                                  )!.ticketsRangeFrom,
                                  style: context.eventText
                                      .style(EventTextKind.badge)
                                      .copyWith(color: _greyText),
                                ),
                                Text(
                                  _formatDate(_from),
                                  style: context.eventText
                                      .style(EventTextKind.bodySmLoose)
                                      .copyWith(color: _darkText),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Arrow
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8.w),
                          child: Container(
                            width: 28.r,
                            height: 28.r,
                            decoration: BoxDecoration(
                              borderRadius: context.eventRadii.full,
                              border: Border.all(
                                color: _t.borderStrong,
                                width: 1,
                              ),
                            ),
                            child: Center(
                              child: PhosphorIcon(
                                PhosphorIconsBold.caretRight,
                                size: 14.r,
                                color: context.eventColors.textPrimary,
                              ),
                            ),
                          ),
                        ),

                        // TO pill
                        Expanded(
                          child: Container(
                            height: 56.h,
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              color: _t.bgSurfaceRaised,
                              borderRadius: context.eventRadii.md,
                              border: Border.all(
                                color: _t.borderFocus,
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  AppLocalizations.of(context)!.ticketsRangeTo,
                                  style: context.eventText
                                      .style(EventTextKind.badge)
                                      .copyWith(color: _greyText),
                                ),
                                Text(
                                  _formatDate(_to),
                                  style: context.eventText
                                      .style(EventTextKind.bodySmLoose)
                                      .copyWith(color: _darkText),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 12.h),

                  // Bottom buttons
                  Row(
                    children: [
                      // Confirm range
                      Expanded(
                        child: GestureDetector(
                          onTap: canConfirm ? _onConfirm : null,
                          child: Container(
                            height: 52.h,
                            decoration: BoxDecoration(
                              color: canConfirm
                                  ? _t.actionPrimaryBg
                                  : _t.actionPrimaryBg.withValues(alpha: 0.4),
                              borderRadius: context.eventRadii.md,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              AppLocalizations.of(context)!.ticketsConfirmRange,
                              style: context.eventText
                                  .style(EventTextKind.bodyLgMedium)
                                  .copyWith(color: _t.textOnPrimary),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(width: 12.w),

                      // Clear
                      GestureDetector(
                        onTap: () => setState(() {
                          _from = null;
                          _to = null;
                        }),
                        child: Container(
                          width: 78.w,
                          height: 52.h,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: context.eventColors.borderDefault,
                              width: 1,
                            ),
                            borderRadius: context.eventRadii.md,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            AppLocalizations.of(context)!.commonClear,
                            style: context.eventText
                                .style(EventTextKind.bodyLgMedium)
                                .copyWith(
                                  color: context.eventColors.textPrimary,
                                ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Month grid (Monday first) of tappable day cells.
class _CalendarGrid extends StatelessWidget {
  final DateTime viewMonth;
  final DateTime? from;
  final DateTime? to;
  final void Function(DateTime) onDayTap;
  final bool isDark;

  const _CalendarGrid({
    required this.viewMonth,
    required this.from,
    required this.to,
    required this.onDayTap,
    required this.isDark,
  });

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(viewMonth.year, viewMonth.month, 1);
    final startOffset = (firstDay.weekday - 1) % 7;
    final daysInMonth = DateTime(viewMonth.year, viewMonth.month + 1, 0).day;
    final rows = ((startOffset + daysInMonth) / 7).ceil();

    return Column(
      children: List.generate(rows, (row) {
        return Row(
          children: List.generate(7, (col) {
            final cellIndex = row * 7 + col;
            final dayNum = cellIndex - startOffset + 1;

            if (dayNum < 1 || dayNum > daysInMonth) {
              return Expanded(child: SizedBox(height: 44.h));
            }

            final day = DateTime(viewMonth.year, viewMonth.month, dayNum);
            final isFrom = from != null && _sameDay(day, from!);
            final isTo = to != null && _sameDay(day, to!);
            final inRange =
                from != null &&
                to != null &&
                day.isAfter(from!) &&
                day.isBefore(to!);
            final isEndpoint = isFrom || isTo;
            final isSingleDay =
                from != null && to != null && _sameDay(from!, to!);

            final bool stripLeft = inRange || (isTo && !isSingleDay);
            final bool stripRight = inRange || (isFrom && !isSingleDay);

            return Expanded(
              child: GestureDetector(
                onTap: () => onDayTap(day),
                child: SizedBox(
                  height: 44.h,
                  child: CustomPaint(
                    painter: _DayCellPainter(
                      isEndpoint: isEndpoint,
                      stripLeft: stripLeft,
                      stripRight: stripRight,
                      primaryColor: context.eventColors.actionPrimaryBg,
                      rangeColor: context.eventColors.bgPrimarySubtle,
                      isDark: isDark,
                    ),
                    child: Center(
                      child: Text(
                        '$dayNum',
                        style: context.eventText
                            .style(EventTextKind.labelMd)
                            .copyWith(
                              color: isEndpoint
                                  ? context.eventColors.textOnPrimary
                                  : context.eventColors.textPrimary,
                            ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      }),
    );
  }
}

/// Day cell: in-range cells get a full-width tinted strip, endpoints a half
/// strip toward the range plus a filled circle (single day: circle only).
class _DayCellPainter extends CustomPainter {
  final bool isEndpoint;
  final bool stripLeft;
  final bool stripRight;
  final bool isDark;
  final Color primaryColor;
  final Color rangeColor;

  const _DayCellPainter({
    required this.isEndpoint,
    required this.stripLeft,
    required this.stripRight,
    required this.isDark,
    required this.primaryColor,
    required this.rangeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = true;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final stripH = size.height * 0.75;
    final stripTop = cy - stripH / 2;
    final stripBottom = cy + stripH / 2;

    if (stripLeft) {
      paint.color = rangeColor;
      canvas.drawRect(Rect.fromLTRB(0, stripTop, cx, stripBottom), paint);
    }

    if (stripRight) {
      paint.color = rangeColor;
      canvas.drawRect(
        Rect.fromLTRB(cx, stripTop, size.width, stripBottom),
        paint,
      );
    }

    if (isEndpoint) {
      paint.color = primaryColor;
      canvas.drawCircle(Offset(cx, cy), size.height * 0.38, paint);
    }
  }

  @override
  bool shouldRepaint(_DayCellPainter old) =>
      old.isEndpoint != isEndpoint ||
      old.stripLeft != stripLeft ||
      old.stripRight != stripRight ||
      old.primaryColor != primaryColor ||
      old.rangeColor != rangeColor;
}
