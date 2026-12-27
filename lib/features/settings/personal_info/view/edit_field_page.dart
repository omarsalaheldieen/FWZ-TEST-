import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/inputs/custom_text_field.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/settings/personal_info/view/personal_info_page.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Single text-field editor (nickname, names, address) with Save.
class EditFieldPage extends StatefulWidget {
  final EditFieldArgs args;

  const EditFieldPage({super.key, required this.args});

  @override
  State<EditFieldPage> createState() => _EditFieldPageState();
}

class _EditFieldPageState extends State<EditFieldPage> {
  late final TextEditingController _ctrl;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.args.initialValue);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final value = _ctrl.text.trim();
    if (widget.args.isRequired && value.isEmpty) return;
    // Nothing changed: close without a request
    if (value == widget.args.initialValue.trim()) {
      context.pop();
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    final success = await widget.args.onSave(value);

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
                            fwz: () => Theme.of(
                              context,
                            ).colorScheme.onSecondaryContainer,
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
                      fwz: Theme.of(context).textTheme.titleMedium?.copyWith(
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
                    CustomTextField(
                      label: widget.args.fieldLabel,
                      hint: widget.args.fieldLabel,
                      icon: PhosphorIconsRegular.pencilSimple,
                      controller: _ctrl,
                      validator: (v) =>
                          widget.args.isRequired &&
                              (v == null || v.trim().isEmpty)
                          ? AppLocalizations.of(context)!.requiredField
                          : null,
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
