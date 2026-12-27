import 'package:flutter/gestures.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/inputs/custom_text_field.dart';
import 'package:fwz/common/inputs/mobile_number_field.dart';
import 'package:fwz/common/layout/app_footer.dart';
import 'package:fwz/common/layout/auth_close_button.dart';
import 'package:fwz/core/app/providers/locale_provider.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/utils/validators.dart';
import 'package:fwz/features/auth/signup/model/signup_model.dart';
import 'package:fwz/features/auth/signup/view_model/signup_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

class SignupPage extends StatelessWidget {
  const SignupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SignUpViewModel(),
      child: Consumer2<SignUpViewModel, LocaleProvider>(
        builder: (context, vm, locale, _) {
          final ui = vm.getUiModel(context);
          final keyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

          return Scaffold(
            resizeToAvoidBottomInset: true,
            bottomNavigationBar: keyboardVisible
                ? const SizedBox.shrink()
                : const SafeArea(top: false, bottom: false, child: AppFooter()),
            body: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => FocusScope.of(context).unfocus(),
              child: Column(
                children: [
                  Expanded(
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 16.h,
                        ),
                        child: Form(
                          key: vm.formKey,
                          child: ListView(
                            children: [
                              const AuthCloseButton(),
                              SizedBox(
                                height:
                                    MediaQuery.of(context).viewInsets.top +
                                    12.h,
                              ),

                              _buildLogoSection(context, ui),
                              SizedBox(height: 20.h),

                              // Full name
                              CustomTextField(
                                label: ui.userName,
                                hint: ui.userNameHint,
                                icon: PhosphorIconsBold.user,
                                controller: vm.fullNameController,
                                validator: (value) {
                                  final local = Validators.validateName(
                                    context,
                                    value,
                                  );
                                  if (local != null) return local;

                                  if (vm.userNameServerError != null) {
                                    final l = AppLocalizations.of(context)!;

                                    switch (vm.userNameServerError) {
                                      case 'username_exists':
                                        return l.username_exists;
                                    }
                                  }

                                  return null;
                                },
                              ),
                              SizedBox(height: 16.h),

                              // Email
                              CustomTextField(
                                label: ui.email,
                                hint: ui.emailHint,
                                icon: PhosphorIconsBold.envelopeSimple,
                                keyboardType: TextInputType.emailAddress,
                                controller: vm.emailController,
                                validator: (value) {
                                  final local = Validators.validateEmail(
                                    context,
                                    value,
                                  );
                                  if (local != null) return local;

                                  if (vm.emailServerError != null) {
                                    final l = AppLocalizations.of(context)!;

                                    switch (vm.emailServerError) {
                                      case 'email_exists':
                                        return l.email_exists;
                                    }
                                  }

                                  return null;
                                },
                              ),
                              SizedBox(height: 16.h),

                              // Phone
                              MobileNumberField(
                                label: ui.mobileNumber,
                                hint: '123-123-1234',
                                controller: vm.phoneController,
                                onCountryChanged: vm.updateCountry,
                                validator: (value) {
                                  final local = Validators.validateMobile(
                                    context,
                                    value,
                                    isoCode: vm.selectedIsoCode,
                                  );
                                  if (local != null) return local;

                                  if (vm.phoneServerError != null) {
                                    final l = AppLocalizations.of(context)!;

                                    switch (vm.phoneServerError) {
                                      case 'phone_exists':
                                        return l.phone_exists;
                                      case 'phone_invalid':
                                        return l.invalidMobile;
                                    }
                                  }

                                  return null;
                                },
                              ),
                              SizedBox(height: 24.h),

                              // Sign-up button
                              CustomButton(
                                text: ui.signUp,
                                icon: PhosphorIconsBold.signIn,
                                isLoading: vm.isLoading,
                                isEnabled: !vm.isLoading,
                                onPressed: () => vm.submit(context),
                              ),

                              SizedBox(height: 20.h),

                              _buildSignInLink(context, ui),
                              SizedBox(height: 20.h),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLogoSection(BuildContext context, SignUpUiModel ui) {
    return Center(
      child: Column(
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
          SizedBox(height: 15.h),
          Text(
            ui.signUpForFree,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          SizedBox(height: 4.h),
          Text(
            ui.createAccount,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignInLink(BuildContext context, SignUpUiModel ui) {
    return Center(
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '${ui.alreadyHaveAccount} ',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w400,
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            ),
            TextSpan(
              text: ui.signIn,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.secondary,
                fontWeight: FontWeight.w400,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () => context.pushReplacement(AppRoutes.login),
            ),
          ],
        ),
      ),
    );
  }
}
