import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/core/utils/ticket_date_format.dart';
import 'package:fwz/features/tickets/model/ticket_filter_models.dart';
import 'package:fwz/features/tickets/view/widgets/ticket_date_picker_sheet.dart';
import 'package:fwz/features/tickets/view_model/tickets_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Swaps the filter sheet for the date picker and back, using only the
/// captured navigator and values (the State is unmounted by then).
void _openDatePickerSafe({
  required NavigatorState navigator,
  required TicketsViewModel vm,
  required Set<String> dayIds,
  required String? priceRangeId,
  required TicketDateRange? customRange,
}) {
  // Pop the filter sheet first
  navigator.pop();

  // Show the date picker on the navigator's overlay context
  TicketDatePickerSheet.show(
    context: navigator.context,
    initialRange: customRange,
    onConfirm: (range) {
      // Confirmed: reopen with 'custom' added and the new range
      final updatedDays = Set<String>.from(dayIds)..add('custom');
      showModalBottomSheet(
        context: navigator.context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => _FilterSheetBody(
          vm: vm,
          initialDayIds: updatedDays,
          initialPriceRangeId: priceRangeId,
          initialCustomRange: range,
        ),
      );
    },
    onBack: () {
      // Back: reopen with the original state
      showModalBottomSheet(
        context: navigator.context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => _FilterSheetBody(
          vm: vm,
          initialDayIds: dayIds,
          initialPriceRangeId: priceRangeId,
          initialCustomRange: customRange,
        ),
      );
    },
  );
}

/// Entry point: [show] opens the filter sheet (this widget builds nothing).
class TicketFilterSheet extends StatelessWidget {
  final TicketsViewModel vm;
  const TicketFilterSheet({super.key, required this.vm});

  static Future<void> show({
    required BuildContext context,
    required TicketsViewModel vm,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _FilterSheetBody(
        vm: vm,
        initialDayIds: Set.from(vm.selectedDayIds),
        initialPriceRangeId: vm.selectedPriceRangeId,
        initialCustomRange: vm.customDateRange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Filter sheet: pending choices held locally, applied to the VM on Show.
class _FilterSheetBody extends StatefulWidget {
  final TicketsViewModel vm;
  final Set<String> initialDayIds;
  final String? initialPriceRangeId;
  final TicketDateRange? initialCustomRange;

  const _FilterSheetBody({
    required this.vm,
    required this.initialDayIds,
    required this.initialPriceRangeId,
    required this.initialCustomRange,
  });

  @override
  State<_FilterSheetBody> createState() => _FilterSheetBodyState();
}

class _FilterSheetBodyState extends State<_FilterSheetBody> {
  late Set<String> _days;
  late String? _price;
  late TicketDateRange? _custom;

  @override
  void initState() {
    super.initState();
    _days = Set.from(widget.initialDayIds);
    _price = widget.initialPriceRangeId;
    _custom = widget.initialCustomRange;
  }

  int get _count => widget.vm.countWithFilters(
    dayIds: _days,
    priceRangeId: _price,
    customRange: _custom,
  );

  String? get _hint {
    if (_days.isEmpty) return null;
    if (_days.contains('custom') && _custom != null) {
      final f = _custom!.from;
      final t = _custom!.to;
      return '${kMonthAbbreviations[f.month - 1]} ${f.day} – ${kMonthAbbreviations[t.month - 1]} ${t.day}, ${t.year}';
    }
    final labels = _days
        .where((id) => id != 'custom')
        .map(
          (id) => kDefaultDayOptions.firstWhere(
            (d) => d.id == id,
            orElse: () => TicketFilterDay(id: id, label: id),
          ),
        )
        .map(_dayLabel)
        .toList();
    return labels.isEmpty ? null : labels.join(', ');
  }

  String _dayLabel(TicketFilterDay d) {
    final l10n = AppLocalizations.of(context)!;
    return switch (d.id) {
      'today' => l10n.ticketsDayToday,
      'tomorrow' => l10n.ticketsDayTomorrow,
      'this_weekend' => l10n.ticketsDayThisWeekend,
      'custom' => l10n.ticketsDayCustom,
      _ => d.label,
    };
  }

  void _toggleDay(String id) {
    if (id == 'custom') {
      // Capture everything before any pop
      final nav = Navigator.of(context);
      final vm = widget.vm;
      final days = Set<String>.from(_days);
      final price = _price;
      final custom = _custom;

      _openDatePickerSafe(
        navigator: nav,
        vm: vm,
        dayIds: days,
        priceRangeId: price,
        customRange: custom,
      );
      return;
    }
    setState(() {
      if (_days.contains(id)) {
        _days.remove(id);
      } else {
        _days.add(id);
      }
    });
  }

  void _onShow() {
    widget.vm.applyFilters(
      dayIds: _days,
      priceRangeId: _price,
      customRange: _custom,
    );
    Navigator.of(context).pop();
  }

  void _onReset() {
    widget.vm.resetFilters();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final count = _count;
    final hint = _hint;

    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: context.eventColors.bgCanvas,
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 50.w,
                      height: 5.h,
                      decoration: BoxDecoration(
                        color: context.eventColors.bgSurfaceRaised,
                        borderRadius: context.eventRadii.full,
                      ),
                    ),
                  ),

                  SizedBox(height: 12.h),

                  // Header
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)!.ticketsFilterTitle,
                          style: context.eventText.style(
                            EventTextKind.displayMd,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 28.r,
                          height: 28.r,
                          decoration: BoxDecoration(
                            borderRadius: context.eventRadii.full,
                            border: Border.all(
                              color: context.eventColors.textSecondary,
                              width: 1,
                            ),
                          ),
                          child: Center(
                            child: PhosphorIcon(
                              PhosphorIconsBold.x,
                              size: 14.r,
                              color: context.eventColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 16.h),

                  // Day section
                  _SectionLabel(
                    label: AppLocalizations.of(context)!.ticketsFilterDay,
                    isDark: isDark,
                  ),
                  SizedBox(height: 10.h),

                  _ChipWrap(
                    chips: kDefaultDayOptions
                        .map(
                          (d) => _ChipData(
                            id: d.id,
                            label: _dayLabel(d),
                            isSelected: _days.contains(d.id),
                          ),
                        )
                        .toList(),
                    onTap: _toggleDay,
                  ),

                  // Date hint row
                  if (hint != null) ...[
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        PhosphorIcon(
                          PhosphorIconsBold.calendar,
                          size: 16.r,
                          color: context.eventColors.textAccent,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          AppLocalizations.of(context)!.ticketsShowingFor,
                          style: context.eventText
                              .style(EventTextKind.bodySm)
                              .copyWith(
                                color: context.eventColors.textSecondary,
                              ),
                        ),
                        Flexible(
                          child: Text(
                            hint,
                            overflow: TextOverflow.ellipsis,
                            style: context.eventText.style(
                              EventTextKind.labelMd,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  SizedBox(height: 14.h),

                  SizedBox(height: 20.h),

                  // Bottom buttons
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _onShow,
                          child: Container(
                            height: 52.h,
                            decoration: BoxDecoration(
                              color: context.eventColors.actionPrimaryBg,
                              borderRadius: context.eventRadii.full,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              count == 1
                                  ? AppLocalizations.of(
                                      context,
                                    )!.ticketsShowOneResult
                                  : AppLocalizations.of(
                                      context,
                                    )!.ticketsShowResults(count),
                              style: context.eventText
                                  .style(EventTextKind.bodyLgMedium)
                                  .copyWith(
                                    color: context.eventColors.textOnPrimary,
                                  ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      GestureDetector(
                        onTap: _onReset,
                        child: Container(
                          width: 78.w,
                          height: 52.h,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: context.eventColors.borderDefault,
                              width: 1,
                            ),
                            borderRadius: context.eventRadii.full,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            AppLocalizations.of(context)!.commonReset,
                            style: context.eventText.style(
                              EventTextKind.bodyLgMedium,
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

class _SectionLabel extends StatelessWidget {
  final String label;
  final bool isDark;
  const _SectionLabel({required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Text(label, style: context.eventText.style(EventTextKind.labelMd));
  }
}

class _ChipData {
  final String id;
  final String label;
  final bool isSelected;
  const _ChipData({
    required this.id,
    required this.label,
    required this.isSelected,
  });
}

class _ChipWrap extends StatelessWidget {
  final List<_ChipData> chips;
  final void Function(String id) onTap;
  const _ChipWrap({required this.chips, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: chips
          .map((c) => _Chip(chip: c, onTap: () => onTap(c.id)))
          .toList(),
    );
  }
}

class _Chip extends StatelessWidget {
  final _ChipData chip;
  final VoidCallback onTap;
  const _Chip({required this.chip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = context.eventColors;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 34.h,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: chip.isSelected ? t.actionPrimaryBg : Colors.transparent,
          border: Border.all(
            color: chip.isSelected ? t.actionPrimaryBorder : t.actionPrimaryBg,
            width: 1,
          ),
          borderRadius: context.eventRadii.full,
        ),
        child: Text(
          chip.label,
          style: context.eventText
              .style(EventTextKind.bodySm)
              .copyWith(
                color: chip.isSelected ? t.textOnPrimary : t.textPrimary,
              ),
        ),
      ),
    );
  }
}
