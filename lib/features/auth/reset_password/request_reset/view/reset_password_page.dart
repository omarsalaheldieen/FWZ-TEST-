import 'package:flutter/gestures.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/inputs/custom_text_field.dart';
import 'package:fwz/common/inputs/mobile_number_field.dart';
import 'package:fwz/common/layout/bottom_help_section.dart';
import 'package:fwz/common/layout/top_actions.dart';
import 'package:fwz/core/app/providers/locale_provider.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/utils/validators.dart';
import 'package:fwz/features/auth/reset_password/request_reset/model/reset_password_model.dart';
import 'package:fwz/features/auth/reset_password/request_reset/view_model/reset_password_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

class ResetPasswordPage extends StatelessWidget {
  const ResetPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ResetPasswordViewModel(),
      child: Consumer2<ResetPasswordViewModel, LocaleProvider>(
        builder: (context, vm, locale, _) {
          final ui = vm.getUiModel(context);
          final l = AppLocalizations.of(context)!;
          final keyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

          return Scaffold(
            resizeToAvoidBottomInset: true,
            bottomNavigationBar: keyboardVisible
                ? const SizedBox.shrink()
                : SafeArea(
                    top: false,
                    bottom: false,
                    child: BottomHelpSection(
                      needHelpText: ui.needHelp,
                      contactSupportText: ui.contactSupport,
                    ),
                  ),
            body: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => FocusScope.of(context).unfocus(),
              child: Column(
                children: [
                  Expanded(
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Form(
                          key: vm.formKey,
                          child: ListView(
                            children: [
                              const TopActions(showBackButton: true),
                              SizedBox(height: 20.h),

                              _buildLogoSection(context, ui),
                              SizedBox(height: 30.h),

                              // Toggle
                              Container(
                                padding: EdgeInsets.all(3.r),
                                height: 50.h,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Row(
                                  children: [
                                    _buildToggleButton(
                                      context,
                                      title: ui.emailLabel,
                                      selected: vm.model.isEmailSelected,
                                      onTap: () => vm.toggleSelection(true),
                                    ),
                                    _buildToggleButton(
                                      context,
                                      title: ui.mobileLabel,
                                      selected: !vm.model.isEmailSelected,
                                      onTap: () => vm.toggleSelection(false),
                                    ),
                                  ],
                                ),
                              ),

                              SizedBox(height: 30.h),

                              if (vm.model.isEmailSelected)
                                CustomTextField(
                                  key: const ValueKey('email'),
                                  label: ui.emailLabel,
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

                                    // Translate the error key in the view
                                    if (vm.emailServerError != null) {
                                      switch (vm.emailServerError) {
                                        case 'user_not_found':
                                          return l.resetAccountNotFound;
                                      }
                                    }
                                    return null;
                                  },
                                )
                              else
                                MobileNumberField(
                                  key: const ValueKey('mobile'),
                                  label: ui.mobileLabel,
                                  hint: '123-123-1234',
                                  controller: vm.mobileController,
                                  validator: (value) {
                                    final local = Validators.validateMobile(
                                      context,
                                      value,
                                      isoCode: vm.selectedIsoCode,
                                    );
                                    if (local != null) return local;

                                    // Translate the error key in the view
                                    if (vm.phoneServerError != null) {
                                      switch (vm.phoneServerError) {
                                        case 'user_not_found':
                                          return l.resetAccountNotFound;
                                      }
                                    }
                                    return null;
                                  },
                                  onCountryChanged: vm.updateCountry,
                                ),

                              SizedBox(height: 30.h),

                              CustomButton(
                                text: ui.sendCode,
                                isEnabled: vm.isValid,
                                isLoading: vm.isLoading,
                                onPressed: vm.isValid
                                    ? () => vm.sendCode(context)
                                    : null,
                              ),

                              SizedBox(height: 16.h),

                              _buildLogInLink(context, ui),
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

  Widget _buildToggleButton(
    BuildContext context, {
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: selected
                  ? AppColors.lightText
                  : Theme.of(context).colorScheme.onPrimary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoSection(BuildContext context, ResetPasswordUiModel ui) {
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
              const SizedBox(width: 16),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            ui.title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(
            ui.description,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogInLink(BuildContext context, ResetPasswordUiModel ui) {
    return Center(
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 16, color: Color(0xFF1E293B)),
          children: [
            TextSpan(
              text: '${ui.rememberPassword} ',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w400,
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            ),
            TextSpan(
              text: ui.backToLogin,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.secondary,
                fontWeight: FontWeight.w400,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  context.go(AppRoutes.login);
                },
            ),
          ],
        ),
      ),
    );
  }
}
