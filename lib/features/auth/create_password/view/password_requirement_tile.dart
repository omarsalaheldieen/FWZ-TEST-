import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

class PasswordRequirementTile extends StatelessWidget {
  final String text;
  final bool isValid;

  const PasswordRequirementTile({
    super.key,
    required this.text,
    required this.isValid,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final iconColor = isValid
        ? context.eventColorOr(
            (p) => p.statusSuccessFg,
            fwz: () => scheme.primary,
          )
        : context.eventColorOr(
            (p) => p.textTertiary,
            fwz: () => scheme.onSecondaryContainer,
          );
    final textColor = isValid
        ? context.eventColorOr((p) => p.textPrimary, fwz: () => scheme.primary)
        : context.eventColorOr(
            (p) => p.textSecondary,
            fwz: () => scheme.onSecondaryContainer,
          );
    return Row(
      children: [
        Icon(
          textDirection: TextDirection.ltr,
          isValid ? PhosphorIconsBold.check : PhosphorIconsBold.x,
          size: 18,
          color: iconColor,
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(color: textColor),
        ),
      ],
    );
  }
}

class PasswordField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final VoidCallback onToggle;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final bool showLockIcon;
  final Iterable<String>? autofillHints;

  const PasswordField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.obscure,
    required this.onToggle,
    this.onChanged,
    this.errorText,
    this.showLockIcon = true,
    this.autofillHints,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hintColor = context.eventColorOr(
      (p) => p.textTertiary,
      fwz: () => theme.colorScheme.onSecondaryContainer,
    );
    final iconColor = context.eventColorOr(
      (p) => p.textPrimary,
      fwz: () => theme.colorScheme.onSecondaryContainer,
    );
    final hasError = errorText != null;
    final errorColor = context.eventColorOr(
      (p) => p.statusDangerFg,
      fwz: () => AppColors.error,
    );
    final isEvent = !context.appColors.isFwz;

    final borderRadius = BorderRadius.circular(12);
    final normalBorder = OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: BorderSide(
        color: context.eventColorOr(
          (p) => p.borderStrong,
          fwz: () => theme.colorScheme.outline,
        ),
        width: 1,
      ),
    );
    final redBorder = OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: BorderSide(color: errorColor, width: 1.5),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label — never changes colour on error
        Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w900,
            color: isEvent ? context.eventColors.textPrimary : null,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          onChanged: onChanged,
          autofillHints: autofillHints,
          autocorrect: false,
          enableSuggestions: false,
          obscuringCharacter: '*',
          style: isEvent
              ? theme.textTheme.titleMedium?.copyWith(
                  color: context.eventColors.textPrimary,
                )
              : null,
          decoration: InputDecoration(
            filled: isEvent ? true : null,
            fillColor: isEvent ? context.eventColors.bgSurface : null,
            hintText: hint,
            hintStyle: theme.textTheme.titleMedium?.copyWith(
              color: hintColor,
              fontWeight: FontWeight.w500,
            ),

            // Lock icon — shown only when showLockIcon is true
            prefixIcon: showLockIcon
                ? Icon(PhosphorIconsBold.lock, color: iconColor)
                : null,
            // Eye icon — never changes colour on error
            suffixIcon: IconButton(
              icon: Icon(
                obscure ? PhosphorIconsBold.eyeClosed : PhosphorIconsBold.eye,
                color: iconColor,
              ),
              onPressed: onToggle,
            ),
            // Only the border turns red on error
            border: normalBorder,
            enabledBorder: hasError ? redBorder : normalBorder,
            focusedBorder: hasError
                ? redBorder
                : isEvent
                ? normalBorder.copyWith(
                    borderSide: BorderSide(
                      color: context.eventColors.borderFocus,
                    ),
                  )
                : null,
            errorBorder: redBorder,
            focusedErrorBorder: redBorder,
          ),
        ),
        // Error message below — no icon, just text
        if (hasError) ...[
          const SizedBox(height: 6),
          Text(
            errorText!,
            style: theme.textTheme.bodySmall?.copyWith(color: errorColor),
          ),
        ],
      ],
    );
  }
}
