import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Route args for [EditBirthdayPage].
class EditBirthdayArgs {
  final DateTime? initialDate;
  final Future<bool> Function(String) onSave; // sends "YYYY-MM-DD"

  const EditBirthdayArgs({required this.initialDate, required this.onSave});
}

/// Date of birth editor: day, month and year wheels, then Save.
class EditBirthdayPage extends StatefulWidget {
  final EditBirthdayArgs args;

  const EditBirthdayPage({super.key, required this.args});

  @override
  State<EditBirthdayPage> createState() => _EditBirthdayPageState();
}

class _EditBirthdayPageState extends State<EditBirthdayPage> {
  // Picker state
  late int _selectedDay;
  late int _selectedMonth;
  late int _selectedYear;

  bool _isLoading = false;
  String? _error;

  // Scroll controllers
  late final FixedExtentScrollController _dayCtrl;
  late final FixedExtentScrollController _monthCtrl;
  late final FixedExtentScrollController _yearCtrl;

  static const int _minYear = 1924;
  static final int _maxYear = DateTime.now().year - 5;

  @override
  void initState() {
    super.initState();
    final initial = widget.args.initialDate ?? DateTime(2000, 1, 1);
    _selectedDay = initial.day;
    _selectedMonth = initial.month;
    _selectedYear = initial.year.clamp(_minYear, _maxYear);

    _dayCtrl = FixedExtentScrollController(initialItem: _selectedDay - 1);
    _monthCtrl = FixedExtentScrollController(initialItem: _selectedMonth - 1);
    _yearCtrl = FixedExtentScrollController(
      initialItem: _selectedYear - _minYear,
    );
  }

  @override
  void dispose() {
    _dayCtrl.dispose();
    _monthCtrl.dispose();
    _yearCtrl.dispose();
    super.dispose();
  }

  // Days in the currently selected month/year
  int get _daysInMonth => DateTime(_selectedYear, _selectedMonth + 1, 0).day;

  // Clamp day when month/year change
  void _clampDay() {
    final max = _daysInMonth;
    if (_selectedDay > max) {
      _selectedDay = max;
      _dayCtrl.jumpToItem(_selectedDay - 1);
    }
  }

  String get _isoDate =>
      '${_selectedYear.toString().padLeft(4, '0')}'
      '-${_selectedMonth.toString().padLeft(2, '0')}'
      '-${_selectedDay.toString().padLeft(2, '0')}';

  Future<void> _save() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final success = await widget.args.onSave(_isoDate);

    if (!mounted) return;

    if (success) {
      context.pop();
    } else {
      setState(() {
        _isLoading = false;
        _error = AppLocalizations.of(context)!.failedToSave;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final border = context.eventColorOr(
      (p) => p.borderStrong,
      fwz: () =>
          isDark ? AppColors.darkBorderColor : AppColors.lightBorderColor,
    );
    final l10n = AppLocalizations.of(context)!;
    final subText = context.eventColorOr(
      (p) => p.textTertiary,
      fwz: () => isDark ? AppColors.darkSubText : AppColors.lightSubText,
    );

    return Scaffold(
      backgroundColor: context.eventColorOr(
        (p) => p.bgCanvas,
        fwz: () => theme.scaffoldBackgroundColor,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top bar
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: Container(
                      width: 35.r,
                      height: 35.r,
                      decoration: BoxDecoration(
                        borderRadius: context.eventRadii.or(
                          EventRadiusToken.full,
                          fwz: 999,
                        ),
                        border: Border.all(color: border, width: 1.5),
                      ),
                      child: Center(
                        child: PhosphorIcon(
                          PhosphorIconsBold.arrowLeft,
                          size: 20.r,
                          color: context.eventColorOr(
                            (p) => p.textPrimary,
                            fwz: () => theme.colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    l10n.editPersonalInfoTitle,
                    style: context.eventText.or(
                      EventTextKind.labelLg,
                      fwz: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Body
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // "Date of Birth" section label
                    Text(
                      l10n.personalInfoDateOfBirth,
                      style: context.eventText.or(
                        EventTextKind.bodySm,
                        fwz: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),

                    // Picker row
                    Expanded(
                      child: Row(
                        children: [
                          // Day
                          _PickerColumn(
                            flex: 2,
                            label: l10n.birthdayDay,
                            itemCount: _daysInMonth,
                            controller: _dayCtrl,
                            labelBuilder: (i) =>
                                (i + 1).toString().padLeft(2, '0'),
                            onChanged: (i) =>
                                setState(() => _selectedDay = i + 1),
                            isDark: isDark,
                            subText: subText,
                            theme: theme,
                          ),

                          SizedBox(width: 8.w),

                          // Month
                          _PickerColumn(
                            flex: 3,
                            label: l10n.birthdayMonth,
                            itemCount: 12,
                            controller: _monthCtrl,
                            labelBuilder: (i) => _monthName(context, i + 1),
                            onChanged: (i) => setState(() {
                              _selectedMonth = i + 1;
                              _clampDay();
                            }),
                            isDark: isDark,
                            subText: subText,
                            theme: theme,
                          ),

                          SizedBox(width: 8.w),

                          // Year
                          _PickerColumn(
                            flex: 3,
                            label: l10n.birthdayYear,
                            itemCount: _maxYear - _minYear + 1,
                            controller: _yearCtrl,
                            labelBuilder: (i) => (_minYear + i).toString(),
                            onChanged: (i) => setState(() {
                              _selectedYear = _minYear + i;
                              _clampDay();
                            }),
                            isDark: isDark,
                            subText: subText,
                            theme: theme,
                          ),
                        ],
                      ),
                    ),

                    if (_error != null) ...[
                      SizedBox(height: 8.h),
                      Text(
                        _error!,
                        style: context.eventText
                            .or(
                              EventTextKind.bodySm,
                              fwz: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.error,
                              ),
                            )
                            ?.copyWith(
                              color: context.eventColorOr(
                                (p) => p.statusDangerFg,
                                fwz: () => AppColors.error,
                              ),
                            ),
                      ),
                    ],

                    SizedBox(height: 16.h),

                    CustomButton(
                      text: l10n.save,
                      isLoading: _isLoading,
                      isEnabled: !_isLoading,
                      onPressed: _save,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _monthName(BuildContext context, int month) {
    // Short month names: Arabic for ar, else English
    final date = DateTime(2000, month);
    final locale = Localizations.localeOf(context).languageCode;
    const enMonths = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    const arMonths = [
      'يناير',
      'فبراير',
      'مارس',
      'إبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    final months = locale == 'ar' ? arMonths : enMonths;
    return months[date.month - 1];
  }
}

/// Label above a CupertinoPicker wheel.
class _PickerColumn extends StatelessWidget {
  final int flex;
  final String label;
  final int itemCount;
  final FixedExtentScrollController controller;
  final String Function(int) labelBuilder;
  final ValueChanged<int> onChanged;
  final bool isDark;
  final Color subText;
  final ThemeData theme;

  const _PickerColumn({
    required this.flex,
    required this.label,
    required this.itemCount,
    required this.controller,
    required this.labelBuilder,
    required this.onChanged,
    required this.isDark,
    required this.subText,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = context.eventColorOr(
      (p) => p.borderDefault,
      fwz: () =>
          isDark ? AppColors.darkBorderColor : AppColors.lightBorderColor,
    );

    return Expanded(
      flex: flex,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Column label (Day / Month / Year)
          Text(
            label,
            style: context.eventText
                .or(
                  EventTextKind.bodySm,
                  fwz: theme.textTheme.bodySmall?.copyWith(
                    color: subText,
                    fontWeight: FontWeight.w500,
                  ),
                )
                ?.copyWith(color: subText),
          ),
          SizedBox(height: 8.h),

          // Picker container
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: context.eventColorOr(
                  (p) => p.bgSurface,
                  fwz: () => theme.colorScheme.secondaryContainer,
                ),
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.xl,
                  fwz: 14,
                ),
                border: Border.all(
                  color: context.eventColorOr(
                    (p) => p.borderDefault,
                    fwz: () => borderColor.withValues(alpha: 0.5),
                  ),
                  width: 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.xl,
                  fwz: 14,
                ),
                child: CupertinoPicker(
                  scrollController: controller,
                  itemExtent: 44.h,
                  selectionOverlay: Container(
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: context.eventColorOr(
                            (p) => p.borderFocus,
                            fwz: () => theme.colorScheme.primary.withValues(
                              alpha: 0.35,
                            ),
                          ),
                          width: 1,
                        ),
                        bottom: BorderSide(
                          color: context.eventColorOr(
                            (p) => p.borderFocus,
                            fwz: () => theme.colorScheme.primary.withValues(
                              alpha: 0.35,
                            ),
                          ),
                          width: 1,
                        ),
                      ),
                    ),
                  ),
                  onSelectedItemChanged: onChanged,
                  children: List.generate(
                    itemCount,
                    (i) => Center(
                      child: Text(
                        labelBuilder(i),
                        style: context.eventText.or(
                          EventTextKind.bodyLgMedium,
                          fwz: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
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
    );
  }
}
