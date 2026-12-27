import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/credential_autofill_group.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/top_actions.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/features/auth/create_password/view/password_requirement_tile.dart';
import 'package:fwz/features/auth/create_password/view/password_strength_section.dart';
import 'package:fwz/features/auth/create_password/view_model/create_password_view_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

class CreatePasswordPage extends StatelessWidget {
  const CreatePasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CreatePasswordViewModel(context.read<AppStateProvider>()),
      child: const _CreatePasswordView(),
    );
  }
}

class _CreatePasswordView extends StatelessWidget {
  const _CreatePasswordView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CreatePasswordViewModel>();
    final ui = vm.getUiModel(context);

    return Scaffold(
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 24.h),
            child: CredentialAutofillGroup(
              username: vm.email,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const TopActions(),
                  SizedBox(height: 20.h),

                  Center(
                    child: Column(
                      children: [
                        // Lock icon
                        Center(
                          child: CircleAvatar(
                            radius: 25.r,
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.primary,
                            child: Icon(
                              PhosphorIconsBold.lock,
                              color: Theme.of(context).colorScheme.onSurface,
                              size: 20.r,
                            ),
                          ),
                        ),

                        SizedBox(height: 15.h),

                        Text(
                          ui.title,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          ui.subtitle,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSecondaryContainer,
                                fontSize: 16.sp,
                              ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 32.h),

                  // Password
                  PasswordField(
                    label: ui.newPassword,
                    hint: ui.enterNewPassword,
                    controller: vm.passwordController,
                    autofillHints: const [AutofillHints.newPassword],
                    obscure: vm.obscurePassword,
                    onToggle: vm.togglePassword,
                    onChanged: vm.onPasswordChanged,
                    errorText: vm.passwordError,
                  ),

                  SizedBox(height: 16.h),

                  // Confirm
                  PasswordField(
                    label: ui.confirmPassword,
                    hint: ui.confirmNewPassword,
                    controller: vm.confirmPasswordController,
                    autofillHints: const [AutofillHints.newPassword],
                    obscure: vm.obscureConfirmPassword,
                    onToggle: vm.toggleConfirmPassword,
                    onChanged: vm.onConfirmPasswordChanged,
                  ),

                  SizedBox(height: 20.h),

                  PasswordStrengthSection(
                    strength: vm,
                    passwordsMatch: vm.passwordsMatch,
                    labels: PasswordStrengthLabels(
                      title: ui.passwordStrength,
                      minCharacters: ui.minCharacters,
                      oneUppercase: ui.oneUppercase,
                      oneLowercase: ui.oneLowercase,
                      oneNumber: ui.oneNumber,
                      passwordsMatch: ui.passwordsMatch,
                    ),
                  ),

                  SizedBox(height: 30.h),

                  if (vm.errorMessage != null) ...[
                    Text(
                      vm.errorMessage!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                    SizedBox(height: 12.h),
                  ],

                  SizedBox(
                    width: double.infinity,
                    child: CustomButton(
                      text: ui.createAccount,
                      isLoading: vm.isLoading,
                      onPressed: vm.isValid && !vm.isLoading
                          ? () => vm.createAccount(context)
                          : null,
                      isEnabled: vm.isValid,
                    ),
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
