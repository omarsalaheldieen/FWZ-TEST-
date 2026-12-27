import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/mixins/password_strength_mixin.dart';
import 'package:fwz/features/auth/create_password/view/password_requirement_tile.dart';
import 'package:material_ui/material_ui.dart';

/// Labels of [PasswordStrengthSection], from the page's UI model.
class PasswordStrengthLabels {
  final String title;
  final String minCharacters;
  final String oneUppercase;
  final String oneLowercase;
  final String oneNumber;
  final String passwordsMatch;

  const PasswordStrengthLabels({
    required this.title,
    required this.minCharacters,
    required this.oneUppercase,
    required this.oneLowercase,
    required this.oneNumber,
    required this.passwordsMatch,
  });
}

/// Five strength bars, the strength label and the rule checklist under a
/// new-password field.
class PasswordStrengthSection extends StatelessWidget {
  const PasswordStrengthSection({
    super.key,
    required this.strength,
    required this.passwordsMatch,
    required this.labels,
  });

  final PasswordStrengthMixin strength;
  final bool passwordsMatch;
  final PasswordStrengthLabels labels;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(
            5,
            (index) => Expanded(
              child: Container(
                height: 6.h,
                margin: EdgeInsets.symmetric(horizontal: 4.w),
                decoration: BoxDecoration(
                  color: index < strength.strengthBars
                      ? strength.strengthColor(context)
                      : context.eventColorOr(
                          (p) => p.bgSurfaceRaised,
                          fwz: () => Colors.grey.shade300,
                        ),
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ),
        ),

        SizedBox(height: 10.h),

        Row(
          children: [
            Text(
              '${labels.title}: ',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: context.eventColorOr(
                  (p) => p.textSecondary,
                  fwz: () => Theme.of(context).colorScheme.onSecondaryContainer,
                ),
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              strength.localizedStrength(context),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: strength.strengthLabelColor(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),

        SizedBox(height: 16.h),

        PasswordRequirementTile(
          text: labels.minCharacters,
          isValid: strength.hasMinLength,
        ),
        SizedBox(height: 10.h),
        PasswordRequirementTile(
          text: labels.oneUppercase,
          isValid: strength.hasUppercase,
        ),
        SizedBox(height: 10.h),
        PasswordRequirementTile(
          text: labels.oneLowercase,
          isValid: strength.hasLowercase,
        ),
        SizedBox(height: 10.h),
        PasswordRequirementTile(
          text: labels.oneNumber,
          isValid: strength.hasNumber,
        ),
        SizedBox(height: 10.h),
        PasswordRequirementTile(
          text: labels.passwordsMatch,
          isValid: passwordsMatch,
        ),
      ],
    );
  }
}
