import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/inputs/otp_input_widget.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/settings/change_contact/view_model/change_contact_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// OTP step of a contact change: code boxes, timer, Verify & Update, resend
/// and a security notice.
class ConfirmContactPage extends StatefulWidget {
  final ChangeContactViewModel vm;
  const ConfirmContactPage({super.key, required this.vm});

  @override
  State<ConfirmContactPage> createState() => _ConfirmContactPageState();
}

class _ConfirmContactPageState extends State<ConfirmContactPage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: widget.vm,
      child: Consumer<ChangeContactViewModel>(
        builder: (ctx, vm, _) => _ConfirmView(vm: vm),
      ),
    );
  }
}

class _ConfirmView extends StatelessWidget {
  final ChangeContactViewModel vm;
  const _ConfirmView({required this.vm});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = context.eventColorOr(
      (p) => p.borderDefault,
      fwz: () =>
          isDark ? AppColors.darkBorderColor : AppColors.lightBorderColor,
    );
    final subText = context.eventColorOr(
      (p) => p.textSecondary,
      fwz: () => isDark ? AppColors.darkSubText : AppColors.lightSubText,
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
            children: [
              // Back button row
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
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 24.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Main OTP card
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(24.r),
                        decoration: BoxDecoration(
                          color: context.eventColorOr(
                            (p) => p.bgSurface,
                            fwz: () => theme.colorScheme.secondaryContainer,
                          ),
                          borderRadius: context.eventRadii.or(
                            EventRadiusToken.full,
                            fwz: 16,
                          ),
                          border: Border.all(color: borderColor, width: 1),
                        ),
                        child: Column(
                          children: [
                            // Lock icon
                            Container(
                              width: 52.r,
                              height: 52.r,
                              decoration: BoxDecoration(
                                color: context.eventColorOr(
                                  (p) => p.bgPrimarySubtle,
                                  fwz: () => AppColors.lightPrimary,
                                ),
                                borderRadius: context.eventRadii.or(
                                  EventRadiusToken.full,
                                  fwz: 999,
                                ),
                              ),
                              child: Center(
                                child: PhosphorIcon(
                                  PhosphorIconsBold.lock,
                                  size: 22.r,
                                  color: context.eventColorOr(
                                    (p) => p.textAccent,
                                    fwz: () => const Color(0xFF0C0C1C),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 16.h),

                            // Title
                            Text(
                              vm.otpPageTitle(context),
                              textAlign: TextAlign.center,
                              style: context.eventText.or(
                                EventTextKind.displayMd,
                                fwz: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            SizedBox(height: 10.h),

                            // Subtitle (bug: repeats otpPageTitle)
                            Text(
                              vm.otpPageTitle(context),
                              textAlign: TextAlign.center,
                              style: context.eventText
                                  .or(
                                    EventTextKind.bodyLg,
                                    fwz: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w400,
                                      color: context.eventColorOr(
                                        (p) => p.textSecondary,
                                        fwz: () => theme
                                            .colorScheme
                                            .onSecondaryContainer,
                                      ),
                                    ),
                                  )
                                  ?.copyWith(
                                    color: context.eventColorOr(
                                      (p) => p.textSecondary,
                                      fwz: () => theme
                                          .colorScheme
                                          .onSecondaryContainer,
                                    ),
                                  ),
                            ),
                            SizedBox(height: 4.h),

                            // The new value, masked
                            Text(
                              vm.maskedOtpDestination,
                              textAlign: TextAlign.center,
                              style: context.eventText.or(
                                EventTextKind.bodyLg,
                                fwz: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                            SizedBox(height: 24.h),

                            // OTP boxes
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: OtpInputWidget(
                                length: vm.codeLength,
                                controller: vm.otpController,
                                focusNode: vm.otpFocusNode,
                                hasError: vm.hasOtpError,
                                onChanged: vm.onOtpChanged,
                                onCompleted: vm.onOtpCompleted,
                                boxWidth: 44.w,
                                boxHeight: 48.h,
                                filledBoxColor: context.eventColorOr(
                                  (p) => p.bgSurface,
                                  fwz: () =>
                                      theme.colorScheme.secondaryContainer,
                                ),
                                errorColor: context.eventColorOr(
                                  (p) => p.statusDangerFg,
                                  fwz: () => AppColors.error,
                                ),
                              ),
                            ),

                            // OTP error message
                            if (vm.hasOtpError && vm.otpError != null)
                              Padding(
                                padding: EdgeInsets.only(top: 10.h),
                                child: Text(
                                  vm.otpError!,
                                  textAlign: TextAlign.center,
                                  style: context.eventText
                                      .or(
                                        EventTextKind.bodySm,
                                        fwz: theme.textTheme.bodySmall
                                            ?.copyWith(color: AppColors.error),
                                      )
                                      ?.copyWith(
                                        color: context.eventColorOr(
                                          (p) => p.statusDangerFg,
                                          fwz: () => AppColors.error,
                                        ),
                                      ),
                                ),
                              ),

                            SizedBox(height: 16.h),

                            // Timer
                            if (vm.timerActive)
                              Text(
                                vm.formattedTime,
                                style: context.eventText
                                    .or(
                                      EventTextKind.bodyLg,
                                      fwz: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w400,
                                        color: subText,
                                      ),
                                    )
                                    .copyWith(color: subText),
                              ),

                            SizedBox(height: 20.h),

                            // Verify & Update button
                            CustomButton(
                              text: AppLocalizations.of(
                                context,
                              )!.contactVerifyAndUpdate,
                              isLoading: vm.isVerifying,
                              isEnabled: vm.isCodeComplete && !vm.isVerifying,
                              onPressed: () => vm.confirmChange(context),
                            ),

                            SizedBox(height: 20.h),

                            // Resend row
                            _ResendRow(vm: vm, subText: subText, theme: theme),

                            // Resend limit message
                            if (vm.resendLimitReached && !vm.timerActive) ...[
                              SizedBox(height: 8.h),
                              Text(
                                AppLocalizations.of(
                                  context,
                                )!.resendLimitMessage,
                                textAlign: TextAlign.center,
                                style: context.eventText
                                    .or(
                                      EventTextKind.bodySm,
                                      fwz: theme.textTheme.bodySmall?.copyWith(
                                        color: subText.withValues(alpha: 0.6),
                                      ),
                                    )
                                    ?.copyWith(
                                      color: subText.withValues(alpha: 0.6),
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      SizedBox(height: 20.h),

                      // Security notice card
                      _SecurityNoticeCard(isDark: isDark, theme: theme),
                    ],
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

/// "Didn't receive the code? Resend" (a spinner while resending).
class _ResendRow extends StatelessWidget {
  final ChangeContactViewModel vm;
  final Color subText;
  final ThemeData theme;

  const _ResendRow({
    required this.vm,
    required this.subText,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    if (vm.isResending) {
      return SizedBox(
        width: 20.r,
        height: 20.r,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: context.eventColorOr(
            (p) => p.actionPrimaryBg,
            fwz: () => AppColors.lightPrimary,
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: vm.canResend ? () => vm.resend(context) : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${AppLocalizations.of(context)!.didntReceiveCode}  ',
            style: context.eventText
                .or(
                  EventTextKind.bodyMd,
                  fwz: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w400,
                    color: context.eventColorOr(
                      (p) => p.textSecondary,
                      fwz: () => theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                )
                ?.copyWith(
                  color: context.eventColorOr(
                    (p) => p.textSecondary,
                    fwz: () => theme.colorScheme.onSecondaryContainer,
                  ),
                ),
          ),
          Text(
            AppLocalizations.of(context)!.resend,
            style: context.eventText
                .or(
                  EventTextKind.bodyMd,
                  fwz: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: vm.canResend
                        ? context.eventColorOr(
                            (p) => p.actionPrimaryBg,
                            fwz: () => theme.colorScheme.primary,
                          )
                        : subText.withValues(alpha: 0.4),
                  ),
                )
                .copyWith(
                  color: vm.canResend
                      ? context.eventColorOr(
                          (p) => p.actionPrimaryBg,
                          fwz: () => theme.colorScheme.primary,
                        )
                      : subText.withValues(alpha: 0.4),
                ),
          ),
        ],
      ),
    );
  }
}

/// Light-blue security notice with fixed bullet points.
class _SecurityNoticeCard extends StatelessWidget {
  final bool isDark;
  final ThemeData theme;

  const _SecurityNoticeCard({required this.isDark, required this.theme});

  @override
  Widget build(BuildContext context) {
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
    final titleColor = context.eventColorOr(
      (p) => p.textPrimary,
      fwz: () => const Color(0xFF1C489E),
    );
    final bulletColor = context.eventColorOr(
      (p) => p.textSecondary,
      fwz: () => const Color(0xFF1C489E),
    );

    final l10n = AppLocalizations.of(context)!;
    final bullets = [
      l10n.contactSecurityOtp,
      l10n.contactSecurityLogged,
      l10n.contactSecurityExpiry,
      l10n.contactSecurityUnique,
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 12),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: context.eventRadii.or(EventRadiusToken.md, fwz: 10),
            ),
            child: Center(
              child: PhosphorIcon(
                PhosphorIconsBold.info,
                size: 20.r,
                color: iconFg,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.contactSecurityNoticeTitle,
                  style: context.eventText
                      .or(
                        EventTextKind.labelMd,
                        fwz: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      )
                      .copyWith(color: titleColor),
                ),
                SizedBox(height: 6.h),
                ...bullets.map(
                  (b) => Padding(
                    padding: EdgeInsets.only(bottom: 4.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '• ',
                          style: context.eventText
                              .or(
                                EventTextKind.bodySmLoose,
                                fwz: TextStyle(
                                  fontSize: 13.sp,
                                  color: bulletColor,
                                  height: 1.4,
                                ),
                              )
                              .copyWith(color: bulletColor),
                        ),
                        Expanded(
                          child: Text(
                            b,
                            style: context.eventText
                                .or(
                                  EventTextKind.bodySmLoose,
                                  fwz: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w400,
                                    color: bulletColor,
                                    height: 1.4,
                                  ),
                                )
                                .copyWith(color: bulletColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
