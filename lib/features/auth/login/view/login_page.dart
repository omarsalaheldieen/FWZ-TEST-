import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fwz/common/inputs/credential_autofill_group.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/inputs/custom_text_field.dart';
import 'package:fwz/common/layout/app_footer.dart';
import 'package:fwz/common/layout/auth_close_button.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/app/providers/locale_provider.dart';
import 'package:fwz/core/errors/app_error_codes.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/utils/validators.dart';
import 'package:fwz/features/auth/login/model/login_model.dart';
import 'package:fwz/features/auth/login/view_model/login_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide TextField;
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (createContext) =>
          LoginViewModel(context.read<AppStateProvider>())
            ..offerSavedAccountOnOpen(createContext),
      child: Consumer2<LoginViewModel, LocaleProvider>(
        builder: (context, vm, locale, _) {
          late final ui = vm.getUiModel(context);

          final keyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

          return Scaffold(
            resizeToAvoidBottomInset: true,

            // Footer, hidden while the keyboard is open
            bottomNavigationBar: keyboardVisible
                ? const SizedBox.shrink()
                : SafeArea(top: false, bottom: false, child: AppFooter()),

            body: Stack(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => FocusScope.of(context).unfocus(),
                  child: Column(
                    children: [
                      // Scrollable content
                      Expanded(
                        child: SafeArea(
                          bottom: false,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 16.h,
                            ),
                            child: CredentialAutofillGroup(
                              child: Form(
                                key: vm.formKey,
                                child: ListView(
                                  children: [
                                    const AuthCloseButton(),
                                    SizedBox(
                                      height:
                                          MediaQuery.of(
                                            context,
                                          ).viewInsets.top +
                                          12.h,
                                    ),

                                    // Logo + title
                                    _buildLogoSection(context, ui),
                                    SizedBox(height: 30.h),

                                    // Identifier field
                                    CustomTextField(
                                      label: ui.loginIdentifier,
                                      hint: ui.loginIdentifierHint,
                                      icon: PhosphorIconsBold.keyhole,
                                      controller: vm.loginIdentifierController,
                                      autofillHints: const [
                                        AutofillHints.username,
                                        AutofillHints.email,
                                      ],
                                      validator: (value) {
                                        if (vm.identifierErrorCode != null) {
                                          final l = AppLocalizations.of(
                                            context,
                                          )!;
                                          switch (vm.identifierErrorCode) {
                                            case AppErrorCode
                                                .authInvalidCredentials:
                                              return l.invalid_credentials;
                                            case AppErrorCode.authLoginLocked:
                                              return l.login_locked;
                                            case AppErrorCode.authAccountLocked:
                                              return l.errorAccountLocked;
                                          }
                                        }

                                        return null;
                                      },
                                    ),

                                    SizedBox(height: 24.h),

                                    // Password field
                                    CustomTextField(
                                      label: ui.password,
                                      hint: ui.passwordHint,
                                      icon: PhosphorIconsBold.lock,
                                      isPassword: true,
                                      controller: vm.passwordController,
                                      autofillHints: const [
                                        AutofillHints.password,
                                      ],
                                      validator: (value) {
                                        final local =
                                            Validators.validatePassword(
                                              context,
                                              value,
                                            );
                                        if (local != null) return local;

                                        if (vm.passwordErrorCode != null) {
                                          final l = AppLocalizations.of(
                                            context,
                                          )!;
                                          switch (vm.passwordErrorCode) {
                                            case AppErrorCode
                                                .authInvalidCredentials:
                                              return l.invalid_credentials;
                                            case AppErrorCode.authLoginLocked:
                                              return l.login_locked;
                                            case AppErrorCode.authAccountLocked:
                                              return l.errorAccountLocked;
                                          }
                                        }

                                        return null;
                                      },
                                    ),

                                    SizedBox(height: 15.h),

                                    // Remember me + forgot password
                                    Row(
                                      children: [
                                        const Spacer(),

                                        // Forgot password
                                        GestureDetector(
                                          onTap: () {
                                            context.push(
                                              AppRoutes.requestResetPassword,
                                            );
                                          },
                                          child: Text(
                                            ui.forgetPassword,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w400,
                                                  color: Theme.of(
                                                    context,
                                                  ).colorScheme.secondary,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: 20.h),

                                    // Login button
                                    CustomButton(
                                      text: ui.signIn,
                                      isLoading: vm.isLoading,
                                      icon: Icons.login_outlined,
                                      onPressed: () => vm.submit(context),
                                    ),

                                    SizedBox(height: 20.h),

                                    // Sign-up link
                                    _buildSignUPLink(context, ui),

                                    SizedBox(height: 20.h),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Logo and welcome title.
  Widget _buildLogoSection(BuildContext context, LoginUiModel ui) {
    return Center(
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                'assets/images/fwz_logo.svg',
                width: 38.r,
                height: 38.r,
                colorFilter: ColorFilter.mode(
                  Theme.of(context).colorScheme.primary,

                  BlendMode.srcIn,
                ),
              ),
              SizedBox(width: 16.w),
            ],
          ),
          SizedBox(height: 15.h),
          Text(
            ui.welcomeBack,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          SizedBox(height: 4.h),
          Text(
            ui.loginToYourAccount,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.w400,
              fontSize: 16.sp,
            ),
          ),
        ],
      ),
    );
  }

  /// Sign-up link.
  Widget _buildSignUPLink(BuildContext context, LoginUiModel ui) {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${ui.didntHaveAccount} ',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w400,
              color: Theme.of(context).colorScheme.onSecondaryContainer,
            ),
          ),
          GestureDetector(
            onTap: () => context.pushReplacement(AppRoutes.signup),
            child: Text(
              ui.signUp,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.secondary,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
