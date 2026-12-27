import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/settings/personal_info/view/personal_info_page.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Gender editor: Male, Female or Other radios, then Save.
class EditGenderPage extends StatefulWidget {
  final EditGenderArgs args;

  const EditGenderPage({super.key, required this.args});

  @override
  State<EditGenderPage> createState() => _EditGenderPageState();
}

class _EditGenderPageState extends State<EditGenderPage> {
  late String _selected;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // API values: MALE, FEMALE, OTHER (anything else → MALE)
    final upper = widget.args.current.toUpperCase();
    if (upper == 'FEMALE') {
      _selected = 'FEMALE';
    } else if (upper == 'OTHER') {
      _selected = 'OTHER';
    } else {
      _selected = 'MALE';
    }
  }

  Future<void> _save() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final success = await widget.args.onSave(_selected);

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
                    // "Gender" label
                    Text(
                      l10n.personalInfoGender,
                      style: context.eventText.or(
                        EventTextKind.bodySm,
                        fwz: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),

                    // Radios (bug: width spacers add no gap in a Column)
                    Column(
                      children: [
                        _GenderOption(
                          label: l10n.genderMale,
                          value: 'MALE',
                          groupValue: _selected,
                          onChanged: (v) => setState(() => _selected = v),
                        ),
                        SizedBox(width: 32.h),
                        _GenderOption(
                          label: l10n.genderFemale,
                          value: 'FEMALE',
                          groupValue: _selected,
                          onChanged: (v) => setState(() => _selected = v),
                        ),
                        SizedBox(width: 32.h),
                        _GenderOption(
                          label: l10n.genderOther,
                          value: 'OTHER',
                          groupValue: _selected,
                          onChanged: (v) => setState(() => _selected = v),
                        ),
                      ],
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

                    const Spacer(),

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
}

/// Custom radio circle with a label.
class _GenderOption extends StatelessWidget {
  final String label;
  final String value;
  final String groupValue;
  final void Function(String) onChanged;

  const _GenderOption({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSelected = value == groupValue;

    return GestureDetector(
      onTap: () => onChanged(value),
      child: Row(
        children: [
          // Radio circle (primary dot when selected)
          Container(
            width: 22.r,
            height: 22.r,
            decoration: BoxDecoration(
              borderRadius: context.eventRadii.or(
                EventRadiusToken.full,
                fwz: 999,
              ),
              border: Border.all(
                color: isSelected
                    ? context.eventColorOr(
                        (p) => p.actionPrimaryBg,
                        fwz: () => theme.colorScheme.primary,
                      )
                    : context.eventColorOr(
                        (p) => p.borderStrong,
                        fwz: () => theme.colorScheme.outline,
                      ),
                width: 1.5,
              ),
            ),
            child: isSelected
                ? Center(
                    child: Container(
                      width: 12.r,
                      height: 12.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.eventColorOr(
                          (p) => p.actionPrimaryBg,
                          fwz: () => theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  )
                : null,
          ),
          SizedBox(width: 8.w),
          Text(
            label,
            style: context.eventText.or(
              EventTextKind.bodyLgMedium,
              fwz: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
