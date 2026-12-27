import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/inputs/custom_text_field.dart';
import 'package:fwz/common/inputs/mobile_number_field.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/core/utils/validators.dart';
import 'package:fwz/features/settings/change_contact/model/change_contact_model.dart';
import 'package:fwz/features/settings/change_contact/view_model/change_contact_view_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Change email / mobile page: info banner, Email/Phone tabs, the current
/// contact and a new-value field that sends a verification code.
class ChangeContactPage extends StatelessWidget {
  final ContactType initialTab;
  const ChangeContactPage({super.key, this.initialTab = ContactType.email});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ChangeContactViewModel(initialTab: initialTab),
      child: const _ChangeContactView(),
    );
  }
}

/// Router entry point that opens on the Email tab.
class ChangeEmailPage extends StatelessWidget {
  const ChangeEmailPage({super.key});
  @override
  Widget build(BuildContext context) =>
      const ChangeContactPage(initialTab: ContactType.email);
}

/// Router entry point that opens on the Phone tab.
class ChangePhonePage extends StatelessWidget {
  const ChangePhonePage({super.key});
  @override
  Widget build(BuildContext context) =>
      const ChangeContactPage(initialTab: ContactType.phone);
}

class _ChangeContactView extends StatefulWidget {
  const _ChangeContactView();
  @override
  State<_ChangeContactView> createState() => _ChangeContactViewState();
}

class _ChangeContactViewState extends State<_ChangeContactView> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChangeContactViewModel>().loadUser();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ChangeContactViewModel>();

    // Re-validate whenever the VM sets an inputError after submit
    if (vm.inputError != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _formKey.currentState?.validate(),
      );
    }
    final ui = vm.getInputUiModel(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = context.eventColorOr(
      (p) => p.borderDefault,
      fwz: () =>
          isDark ? AppColors.darkBorderColor : AppColors.lightBorderColor,
    );

    return Scaffold(
      backgroundColor: context.eventColorOr(
        (p) => p.bgCanvas,
        fwz: () => theme.scaffoldBackgroundColor,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Container(
                        width: 35.r,
                        height: 35.r,
                        decoration: BoxDecoration(
                          borderRadius: context.eventRadii.or(
                            EventRadiusToken.full,
                            fwz: 999,
                          ),
                          border: Border.all(color: borderColor, width: 1.5),
                        ),
                        child: Center(
                          child: PhosphorIcon(
                            PhosphorIconsBold.arrowLeft,
                            size: 20.r,
                            color: context.eventColorOr(
                              (p) => p.textSecondary,
                              fwz: () => theme.colorScheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Page title
                        Text(
                          ui.pageTitle,
                          style: context.eventText.or(
                            EventTextKind.displayMd,
                            fwz: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        SizedBox(height: 16.h),

                        // Info banner
                        _InfoBanner(text: ui.infoBannerText, isDark: isDark),
                        SizedBox(height: 24.h),

                        // Tab switcher
                        _TabSwitcher(
                          selected: vm.selectedTab,
                          emailLabel: ui.emailTabLabel,
                          phoneLabel: ui.phoneTabLabel,
                          onSwitch: vm.switchTab,
                          isDark: isDark,
                        ),
                        SizedBox(height: 16.h),

                        // Current contact: follows otpChannel, not the tab
                        if (vm.userLoaded)
                          _CurrentContactCard(
                            label: vm.isOtpChannelEmail
                                ? ui.currentEmailLabel
                                : ui.currentPhoneLabel,
                            value: vm.isOtpChannelEmail
                                ? vm.currentEmail
                                : (vm.currentPhone.isEmpty
                                      ? '—'
                                      : vm.currentPhone),
                            isVerified: vm.isCurrentContactVerified,
                            verifiedLabel: ui.verifiedLabel,
                            isDark: isDark,
                            theme: theme,
                          ),
                        SizedBox(height: 16.h),

                        // New value input
                        if (vm.selectedTab == ContactType.email)
                          CustomTextField(
                            label: ui.emailFieldLabel,
                            hint: ui.emailFieldHint,
                            icon: PhosphorIconsBold.envelopeSimple,
                            controller: vm.inputController,
                            keyboardType: TextInputType.emailAddress,
                            // Format check first, then server error
                            validator: (v) =>
                                Validators.validateEmail(context, v) ??
                                vm.inputError,
                          )
                        else
                          MobileNumberField(
                            label: ui.phoneFieldLabel,
                            hint: ui.phoneFieldHint,
                            controller: vm.inputController,
                            // Format check first, then server error
                            validator: (v) =>
                                Validators.validateMobile(
                                  context,
                                  v,
                                  isoCode: vm.selectedIsoCode,
                                ) ??
                                vm.inputError,
                            onCountryChanged: vm.updateCountry,
                          ),

                        SizedBox(height: 20.h),

                        // Submit button
                        CustomButton(
                          text: ui.buttonLabel,
                          isLoading: vm.isSubmitting,
                          isEnabled: !vm.isSubmitting,
                          onPressed: () {
                            // Validate first (shows field errors)
                            if (_formKey.currentState!.validate()) {
                              vm.submitChange(context);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Blue info banner.
class _InfoBanner extends StatelessWidget {
  final String text;
  final bool isDark;
  const _InfoBanner({required this.text, required this.isDark});

  @override
  Widget build(BuildContext context) {
    // FWZ: fixed light blue in both modes
    final bgColor = context.eventColorOr(
      (p) => p.statusInfoBg,
      fwz: () => const Color(0xFFF5F8FF),
    );
    final borderColor = context.eventColorOr(
      (p) => p.statusInfoBorder,
      fwz: () => const Color(0xFFBBD1FC),
    );
    final iconBg = context.eventColorOr(
      (p) => p.statusInfoBorder,
      fwz: () => const Color(0xFFBBD1FC),
    );
    final iconFg = context.eventColorOr(
      (p) => p.statusInfoFg,
      fwz: () => const Color(0xFF2763D8),
    );
    final textColor = context.eventColorOr(
      (p) => p.textPrimary,
      fwz: () => const Color(0xFF1C489E),
    );

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 12),
            ),
            child: Center(
              child: PhosphorIcon(
                PhosphorIconsBold.info,
                size: 22.r,
                color: iconFg,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              text,
              style: context.eventText
                  .or(
                    EventTextKind.bodyMd,
                    fwz: Theme.of(
                      context,
                    ).textTheme.titleSmall?.copyWith(color: textColor),
                  )
                  ?.copyWith(color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}

/// Email / Phone pill tab switcher.
class _TabSwitcher extends StatelessWidget {
  final ContactType selected;
  final String emailLabel;
  final String phoneLabel;
  final void Function(ContactType) onSwitch;
  final bool isDark;

  const _TabSwitcher({
    required this.selected,
    required this.emailLabel,
    required this.phoneLabel,
    required this.onSwitch,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    var activeColor = context.eventColorOr(
      (p) => p.actionPrimaryBg,
      fwz: () => theme.colorScheme.primary,
    ); // #0AE065
    final inactiveBg = Colors.transparent;
    final inactiveText = context.eventColorOr(
      (p) => p.textPrimary,
      fwz: () => isDark ? AppColors.darkText : AppColors.lightText,
    );
    final activeText = context.eventColorOr(
      (p) => p.textOnPrimary,
      fwz: () => isDark ? AppColors.lightText : AppColors.darkText,
    );

    return Container(
      height: 52.h,
      padding: EdgeInsets.all(3.r),
      decoration: BoxDecoration(
        borderRadius: context.eventRadii.or(EventRadiusToken.lg, fwz: 14),
        border: Border.all(
          color: context.eventColorOr(
            (p) => p.borderDefault,
            fwz: () => theme.colorScheme.outline,
          ),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          _Tab(
            label: emailLabel,
            isActive: selected == ContactType.email,
            activeColor: activeColor,
            inactiveBg: inactiveBg,
            activeText: activeText,
            inactiveText: inactiveText,
            onTap: () => onSwitch(ContactType.email),
          ),
          SizedBox(width: 4.w),
          _Tab(
            label: phoneLabel,
            isActive: selected == ContactType.phone,
            activeColor: activeColor,
            inactiveBg: inactiveBg,
            activeText: activeText,
            inactiveText: inactiveText,
            onTap: () => onSwitch(ContactType.phone),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final bool isActive;
  final Color activeColor;
  final Color inactiveBg;
  final Color activeText;
  final Color inactiveText;
  final VoidCallback onTap;

  const _Tab({
    required this.label,
    required this.isActive,
    required this.activeColor,
    required this.inactiveBg,
    required this.activeText,
    required this.inactiveText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          height: double.infinity,
          decoration: BoxDecoration(
            color: isActive ? activeColor : inactiveBg,
            borderRadius: context.eventRadii.or(EventRadiusToken.lg, fwz: 11),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: context.eventText
                .or(
                  EventTextKind.bodyLgMedium,
                  fwz: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: isActive ? activeText : inactiveText,
                  ),
                )
                ?.copyWith(color: isActive ? activeText : inactiveText),
          ),
        ),
      ),
    );
  }
}

/// Current contact card with a Verified badge.
class _CurrentContactCard extends StatelessWidget {
  final String label;
  final String value;
  final bool isVerified;
  final String verifiedLabel;
  final bool isDark;
  final ThemeData theme;

  const _CurrentContactCard({
    required this.label,
    required this.value,
    required this.isVerified,
    required this.verifiedLabel,
    required this.isDark,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: context
            .eventColorOr(
              (p) => p.actionPrimaryBg,
              fwz: () => theme.colorScheme.secondary,
            )
            .withValues(alpha: 0.1),
        borderRadius: context.eventRadii.or(EventRadiusToken.lg, fwz: 12),
        border: Border.all(
          color: context
              .eventColorOr(
                (p) => p.actionPrimaryBg,
                fwz: () => theme.colorScheme.primary,
              )
              .withValues(alpha: 0.8),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: context.eventText
                      .or(
                        EventTextKind.bodyMd,
                        fwz: theme.textTheme.titleSmall?.copyWith(
                          color: context.eventColorOr(
                            (p) => p.textSecondary,
                            fwz: () => theme.colorScheme.onSecondaryContainer,
                          ),
                          fontWeight: FontWeight.w400,
                        ),
                      )
                      ?.copyWith(
                        color: context.eventColorOr(
                          (p) => p.textSecondary,
                          fwz: () => theme.colorScheme.onSecondaryContainer,
                        ),
                      ),
                ),
                SizedBox(height: 2.h),
                Text(
                  value,
                  style: context.eventText
                      .or(
                        EventTextKind.labelLg,
                        fwz: theme.textTheme.titleMedium?.copyWith(
                          color: context.eventColorOr(
                            (p) => p.textPrimary,
                            fwz: () => theme.colorScheme.onPrimary,
                          ),
                          fontWeight: FontWeight.w900,
                        ),
                      )
                      ?.copyWith(
                        color: context.eventColorOr(
                          (p) => p.textPrimary,
                          fwz: () => theme.colorScheme.onPrimary,
                        ),
                      ),
                ),
              ],
            ),
          ),
          if (isVerified)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: context.eventColorOr(
                  (p) => p.statusSuccessBg,
                  fwz: () => isDark
                      ? AppColors.greenLightDarkMode
                      : AppColors.greenLightLightMode,
                ),
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.full,
                  fwz: 20,
                ),
              ),
              child: Text(
                verifiedLabel,
                style: context.eventText
                    .or(
                      EventTextKind.bodySm,
                      fwz: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: context.eventColorOr(
                          (p) => p.statusSuccessFg,
                          fwz: () => isDark
                              ? AppColors.greenDarkDarkMode
                              : AppColors.greenDarkLightMode,
                        ),
                      ),
                    )
                    .copyWith(
                      color: context.eventColorOr(
                        (p) => p.statusSuccessFg,
                        fwz: () => isDark
                            ? AppColors.greenDarkDarkMode
                            : AppColors.greenDarkLightMode,
                      ),
                    ),
              ),
            ),
        ],
      ),
    );
  }
}
