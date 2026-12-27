import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/credential_autofill_group.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/auth/create_password/view/password_requirement_tile.dart';
import 'package:fwz/features/auth/create_password/view/password_strength_section.dart';
import 'package:fwz/features/settings/change_password/view/password_changed_dialog.dart'; // PasswordChangedBottomSheet
import 'package:fwz/features/settings/change_password/view_model/change_password_view_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Change password: current/new/confirm fields, strength bars and
/// requirements. On success a sheet offers Go to Sign In, which signs out.
class ChangePasswordPage extends StatelessWidget {
  const ChangePasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ChangePasswordViewModel(),
      child: const _ChangePasswordView(),
    );
  }
}

class _ChangePasswordView extends StatefulWidget {
  const _ChangePasswordView();

  @override
  State<_ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<_ChangePasswordView> {
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ChangePasswordViewModel>();
    final ui = vm.getUiModel(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final border = context.eventColorOr(
      (p) => p.borderStrong,
      fwz: () =>
          isDark ? AppColors.darkBorderColor : AppColors.lightBorderColor,
    );

    // Success sheet once the VM sets the flag
    if (vm.showSuccessDialog) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        vm.showSuccessDialog = false;
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          barrierColor: context.eventColorOr(
            (p) => p.bgOverlay,
            fwz: () => Colors.black.withValues(alpha: 0.6),
          ),
          isDismissible: false,
          enableDrag: false,
          builder: (_) => PasswordChangedBottomSheet(
            onGoToSignIn: () async {
              Navigator.of(context).pop();
              final appState = context.read<AppStateProvider>();
              await appState.signOut();
              // The router redirect then sends the user to /login
            },
          ),
        );
      });
    }

    return Scaffold(
      backgroundColor: context.eventColorOr(
        (p) => p.bgCanvas,
        fwz: () => theme.scaffoldBackgroundColor,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 24.h),
            child: CredentialAutofillGroup(
              username: context.read<UserProvider>().user?.email,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back button
                  SizedBox(height: 16.h),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 35.r,
                      height: 35.r,
                      decoration: BoxDecoration(
                        borderRadius: context.eventRadii.or(
                          EventRadiusToken.full,
                          fwz: 999,
                        ),
                        border: Border.all(color: border, width: 1.5),
                      ),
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
                  SizedBox(height: 20.h),

                  // Title
                  Text(
                    ui.title,
                    style: context.eventText.or(
                      EventTextKind.displayMd,
                      fwz: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),

                  SizedBox(height: 25.h),

                  // Current password
                  PasswordField(
                    label: ui.currentPassword,
                    hint: ui.enterCurrentPassword,
                    controller: vm.currentPasswordController,
                    autofillHints: const [AutofillHints.password],
                    obscure: vm.obscureCurrent,
                    onToggle: vm.toggleCurrent,
                    onChanged: vm.onCurrentPasswordChanged,
                    errorText: vm.currentPasswordError,
                    showLockIcon: false,
                  ),

                  SizedBox(height: 16.h),

                  // New password
                  PasswordField(
                    label: ui.newPassword,
                    hint: ui.enterNewPassword,
                    controller: vm.newPasswordController,
                    autofillHints: const [AutofillHints.newPassword],
                    obscure: vm.obscureNew,
                    onToggle: vm.toggleNew,
                    onChanged: vm.onNewPasswordChanged,
                    errorText: vm.newPasswordError,
                    showLockIcon: false,
                  ),

                  SizedBox(height: 16.h),

                  // Confirm password
                  PasswordField(
                    label: ui.confirmPassword,
                    hint: ui.confirmNewPassword,
                    controller: vm.confirmPasswordController,
                    autofillHints: const [AutofillHints.newPassword],
                    obscure: vm.obscureConfirm,
                    onToggle: vm.toggleConfirm,
                    onChanged: vm.onConfirmPasswordChanged,
                    errorText:
                        vm.newPasswordError, // Mirrors the new-password error
                    showLockIcon: false,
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

                  const SizedBox(height: 24),

                  // Submit
                  SizedBox(
                    width: double.infinity,
                    child: CustomButton(
                      text: ui.changePassword,
                      isLoading: vm.isLoading,
                      isEnabled: vm.isValid,
                      onPressed: vm.isValid && !vm.isLoading
                          ? () => vm.changePassword(context)
                          : null,
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
