import 'package:cached_network_image/cached_network_image.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/core/utils/phone_utils.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class MobileNumberField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final String? Function(String?)? validator;
  final void Function(Country)? onCountryChanged;

  const MobileNumberField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.validator,
    this.onCountryChanged,
  });

  @override
  State<MobileNumberField> createState() => _MobileNumberFieldState();
}

class _MobileNumberFieldState extends State<MobileNumberField> {
  final FocusNode _focusNode = FocusNode();
  final _fieldKey = GlobalKey<FormFieldState<String>>();
  Country _country = CountryParser.parseCountryCode(PhoneUtils.defaultIsoCode);

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {}); // Repaint the border on focus changes
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _openCountryPicker() {
    showCountryPicker(
      context: context,
      showPhoneCode: true,
      showSearch: true,
      onSelect: (country) {
        setState(() => _country = country);
        if (widget.onCountryChanged != null) {
          widget.onCountryChanged!(country);
        }
        // The number's validity depends on the country
        if (widget.controller.text.isNotEmpty) {
          _fieldKey.currentState?.validate();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = context.eventRadii.or(EventRadiusToken.md, fwz: 12);

    return FormField<String>(
      key: _fieldKey,
      validator:
          widget.validator ??
          (v) => v == null || v.isEmpty
              ? AppLocalizations.of(context)!.requiredField
              : null,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      builder: (state) {
        final bool hasError = state.hasError;
        final bool isFocused = _focusNode.hasFocus;

        Color borderColor = context.eventColorOr(
          (p) => p.borderDefault,
          fwz: () => Theme.of(context).colorScheme.outline,
        );
        double borderWidth = 1;

        if (hasError) {
          borderColor = context.eventColorOr(
            (p) => p.statusDangerFg,
            fwz: () => AppColors.error,
          );
          borderWidth = isFocused ? 2 : 1;
        } else if (isFocused) {
          borderColor = context.eventColorOr(
            (p) => p.actionPrimaryBg,
            fwz: () => Theme.of(context).colorScheme.primary,
          );
          borderWidth = 2;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.label,
              style: context.eventText.or(
                EventTextKind.labelMd,
                fwz: Theme.of(context).textTheme.labelMedium,
              ),
            ),
            SizedBox(height: 6.h),

            Container(
              height: 53.h,
              decoration: BoxDecoration(
                color: context.eventColorOr(
                  (p) => p.bgSurface,
                  fwz: () => Theme.of(context).colorScheme.secondaryContainer,
                ),
                borderRadius: borderRadius,
                border: Border.all(color: borderColor, width: borderWidth),
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: _openCountryPicker,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: context.eventRadii.or(
                              EventRadiusToken.md,
                              fwz: 999,
                            ),
                            child: CachedNetworkImage(
                              imageUrl:
                                  'https://flagcdn.com/w40/${_country.countryCode.toLowerCase()}.png',
                              width: 26.r,
                              height: 26.r,
                              fit: BoxFit.cover,

                              // While loading
                              placeholder: (context, url) => SizedBox(
                                width: 26.r,
                                height: 26.r,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),

                              // Load error (offline or broken link)
                              errorWidget: (context, url, error) => Container(
                                width: 26.r,
                                height: 26.r,
                                alignment: Alignment.center,
                                color: Colors.grey.shade300,
                                child: Icon(
                                  Icons.flag,
                                  size: 16.r,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 6.w),
                          const Icon(Icons.keyboard_arrow_down),
                        ],
                      ),
                    ),
                  ),

                  Container(
                    width: 1,
                    height: 32.h,
                    color: borderColor.withValues(alpha: 0.5),
                  ),

                  SizedBox(width: 8.w),

                  Text(
                    '+${_country.phoneCode}',
                    style: context.eventText
                        .or(
                          EventTextKind.bodyLg,
                          fwz: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w400,
                            color: context.eventColorOr(
                              (p) => p.textSecondary,
                              fwz: () => Theme.of(
                                context,
                              ).colorScheme.onSecondaryContainer,
                            ),
                          ),
                        )
                        .copyWith(
                          color: context.eventColorOr(
                            (p) => p.textSecondary,
                            fwz: () => Theme.of(
                              context,
                            ).colorScheme.onSecondaryContainer,
                          ),
                        ),
                  ),

                  Expanded(
                    child: TextField(
                      inputFormatters: [
                        FilteringTextInputFormatter.deny(
                          RegExp(
                            r'[\u0600-\u06FF]',
                          ), // Deny Arabic letters only
                        ),
                      ],
                      style: context.eventText.or(
                        EventTextKind.bodyLgMedium,
                        fwz: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      controller: widget.controller,
                      focusNode: _focusNode,
                      keyboardType: TextInputType.phone,
                      onChanged: (v) => state.didChange(v),
                      decoration: InputDecoration(
                        hintText: widget.hint,
                        hintStyle: context.eventText
                            .or(
                              EventTextKind.bodyLg,
                              fwz: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: context.eventColorOr(
                                      (p) => p.textSecondary,
                                      fwz: () => Theme.of(
                                        context,
                                      ).colorScheme.onSecondaryContainer,
                                    ),
                                    fontWeight: FontWeight.w400,
                                  ),
                            )
                            ?.copyWith(
                              color: context.eventColorOr(
                                (p) => p.textSecondary,
                                fwz: () => Theme.of(
                                  context,
                                ).colorScheme.onSecondaryContainer,
                              ),
                            ),
                        border: InputBorder.none,
                        filled: true,
                        fillColor: Colors.transparent, // keep container bg
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (hasError) ...[
              SizedBox(height: 6.h),
              Text(
                state.errorText!,
                style: context.eventText
                    .or(
                      EventTextKind.bodyMd,
                      fwz: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w400,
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
          ],
        );
      },
    );
  }
}
