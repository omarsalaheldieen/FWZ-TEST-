import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

class CustomTextField extends StatefulWidget {
  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final Color? backgroundColor;
  final bool isPassword;
  final Iterable<String>? autofillHints;

  const CustomTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.backgroundColor,
    this.isPassword = false,
    this.autofillHints,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    final borderRadius = context.eventRadii.or(EventRadiusToken.md, fwz: 12);

    // Event themes: field colours from the theme tokens.
    final focusColor = context.eventColorOr((p) => p.borderFocus, fwz: () => Theme.of(context).colorScheme.primary);
    final enabledColor =
        context.eventColorOr((p) => p.borderStrong, fwz: () => Theme.of(context).colorScheme.outline);
    final iconColor = context.eventColorOr((p) => p.textTertiary, fwz: () => Theme.of(context).colorScheme.surface);
    final errorColor = context.eventColorOr((p) => p.statusDangerFg, fwz: () => AppColors.error);
    final hintColor =
        context.eventColorOr((p) => p.textTertiary, fwz: () => Theme.of(context).colorScheme.onSecondaryContainer);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: context.eventText.or(EventTextKind.labelMd, fwz: Theme.of(context).textTheme.labelMedium)),
        SizedBox(height: 6.h),
        TextFormField(
          inputFormatters: [
            FilteringTextInputFormatter.deny(
              RegExp(r'[\u0600-\u06FF]'), // Deny Arabic letters only
            ),
          ],
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          autofillHints: widget.autofillHints,
          autocorrect: !widget.isPassword,
          enableSuggestions: !widget.isPassword,
          style: context.eventText.or(EventTextKind.bodyLgMedium, fwz: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500)),
          cursorColor: context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => focusColor),
          obscuringCharacter: '*',
          obscureText: widget.isPassword ? _obscureText : false,
          validator:
              widget.validator ??
              (v) => v == null || v.isEmpty
                  ? AppLocalizations.of(context)!.requiredField
                  : null,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(
            errorStyle: context.eventText.or(EventTextKind.bodyMd, fwz: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: errorColor,
              fontWeight: FontWeight.w400,
            ))?.copyWith(color: errorColor),
            hintText: widget.hint,
            hintStyle: context.eventText.or(EventTextKind.bodyLg, fwz: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: hintColor,
              fontWeight: FontWeight.w400,
            ))?.copyWith(color: hintColor),
            prefixIcon: Icon(widget.icon, color: iconColor),

            // Password toggle
            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(
                      color: context.eventColorOr((p) => p.textSecondary, fwz: () => Theme.of(context).colorScheme.onSecondaryContainer),
                      _obscureText
                          ? PhosphorIconsBold.eyeClosed
                          : PhosphorIconsBold.eye,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureText = !_obscureText;
                      });
                    },
                  )
                : null,

            filled: true,
            fillColor:
                widget.backgroundColor ??
                context.eventColorOr((p) => p.bgSurface, fwz: () => Theme.of(context).colorScheme.secondaryContainer),

            enabledBorder: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: BorderSide(color: enabledColor, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: BorderSide(color: focusColor, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: BorderSide(
                color: context.eventColorOr((p) => p.statusDangerFg, fwz: () => Theme.of(context).colorScheme.error),
                width: 1,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: borderRadius,
              borderSide: BorderSide(
                color: context.eventColorOr((p) => p.statusDangerFg, fwz: () => Theme.of(context).colorScheme.error),
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
