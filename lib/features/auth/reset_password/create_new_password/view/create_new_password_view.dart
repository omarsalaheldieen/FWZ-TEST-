import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/credential_autofill_group.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/top_actions.dart';
import 'package:fwz/features/auth/create_password/view/password_requirement_tile.dart';
import 'package:fwz/features/auth/create_password/view/password_strength_section.dart';
import 'package:fwz/features/auth/reset_password/create_new_password/view_model/create_new_password_view_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

class CreateNewPasswordPage extends StatelessWidget {
  const CreateNewPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CreateNewPasswordViewModel(),
      child: const _CreateNewPasswordView(),
    );
  }
}

class _CreateNewPasswordView extends StatefulWidget {
  const _CreateNewPasswordView();

  @override
  State<_CreateNewPasswordView> createState() => _CreateNewPasswordViewState();
}

class _CreateNewPasswordViewState extends State<_CreateNewPasswordView> {
  late CreateNewPasswordViewModel vm;
  bool _isInitDone = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      vm = context.read<CreateNewPasswordViewModel>();
      await vm.init();
      if (mounted) {
        setState(() {
          _isInitDone = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitDone) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    vm = context.watch<CreateNewPasswordViewModel>();
    final ui = vm.getUiModel(context);

    return Scaffold(
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 24.h),
            child: CredentialAutofillGroup(
              username: vm.autofillUsername,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const TopActions(),
                  SizedBox(height: 20.h),

                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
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
                        SizedBox(height: 15.h),
                        Text(
                          ui.title,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          textAlign: TextAlign.center,
                          "${ui.subtitle}\n${vm.contact ?? ''}",
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSecondaryContainer,
                                fontWeight: FontWeight.w400,
                              ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 25.h),

                  // Password field
                  PasswordField(
                    label: ui.newPassword,
                    hint: ui.enterNewPassword,
                    controller: vm.passwordController,
                    autofillHints: const [AutofillHints.newPassword],
                    obscure: vm.obscurePassword,
                    onToggle: vm.togglePassword,
                    onChanged: vm.onPasswordChanged,
                  ),

                  SizedBox(height: 16.h),

                  // Confirm password field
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

                  // Strength bars (5)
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

                  SizedBox(
                    width: double.infinity,
                    child: CustomButton(
                      text: ui.title,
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
