import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/inputs/otp_input_widget.dart';
import 'package:fwz/common/layout/bottom_help_section.dart';
import 'package:fwz/common/layout/top_actions.dart';
import 'package:fwz/features/auth/otp_code/view_model/otp_code_view_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// 6-digit OTP entry screen; [create] picks the flow (sign-up or reset).
class OtpCodePage extends StatefulWidget {
  const OtpCodePage({super.key, required this.create});

  final OtpCodeViewModel Function() create;

  @override
  State<OtpCodePage> createState() => _OtpCodePageState();
}

class _OtpCodePageState extends State<OtpCodePage> {
  late OtpCodeViewModel vm;

  @override
  void initState() {
    super.initState();
    vm = widget.create();
    vm.init();
  }

  @override
  void dispose() {
    vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: vm,
      child: Consumer<OtpCodeViewModel>(
        builder: (context, vm, _) {
          final ui = vm.getUiModel(context);
          final keyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

          if (vm.isLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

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
                        child: ListView(
                          children: [
                            const TopActions(showBackButton: true),

                            SizedBox(height: 20.h),

                            // Lock icon
                            Center(
                              child: CircleAvatar(
                                radius: 25.r,
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.primary,
                                child: Icon(
                                  PhosphorIconsBold.lock,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                  size: 20.r,
                                ),
                              ),
                            ),

                            SizedBox(height: 15.h),

                            // Title
                            Text(
                              ui.enterCode,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),

                            SizedBox(height: 8.h),

                            // Subtitle
                            Text(
                              "${ui.verificationSubtitle}\n${vm.contact ?? ''}",
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w400,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSecondaryContainer,
                                  ),
                            ),

                            SizedBox(height: 30.h),

                            // OTP input
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: OtpInputWidget(
                                length: vm.codeLength,
                                controller: vm.otpController,
                                focusNode: vm.otpFocusNode,
                                hasError: vm.hasError,
                                onChanged: vm.onCodeChanged,
                                onCompleted: vm.onCodeCompleted,
                                boxWidth: 50.w,
                                boxHeight: 48.h,
                              ),
                            ),

                            // Error message
                            if (vm.hasError && vm.errorMessage != null)
                              Padding(
                                padding: EdgeInsets.only(top: 10.h),
                                child: Text(
                                  vm.errorMessage!,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: Colors.red),
                                ),
                              ),

                            SizedBox(height: 12.h),

                            // Timer
                            if (vm.timerActive)
                              Text(
                                vm.formattedTime,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w400,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSecondaryContainer,
                                    ),
                              ),

                            SizedBox(height: 15.h),

                            // Verify button
                            SizedBox(
                              width: double.infinity,
                              height: 50.h,
                              child: CustomButton(
                                text: ui.verify,
                                isLoading: vm.isVerifying,
                                isEnabled: vm.isComplete,
                                onPressed: () => vm.isComplete
                                    ? vm.verifyCode(context)
                                    : null,
                              ),
                            ),

                            SizedBox(height: 20.h),

                            // Resend
                            Center(
                              child: GestureDetector(
                                onTap: vm.canResend && !vm.isResending
                                    ? () => vm.resendCode(context)
                                    : null,
                                child: vm.isResending
                                    ? SizedBox(
                                        width: 16.r,
                                        height: 16.r,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                        ),
                                      )
                                    : Text.rich(
                                        TextSpan(
                                          text: '${ui.didntReceive} ',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onSecondaryContainer,
                                              ),
                                          children: [
                                            TextSpan(
                                              text: ui.resend,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleSmall
                                                  ?.copyWith(
                                                    color: vm.canResend
                                                        ? Theme.of(
                                                            context,
                                                          ).colorScheme.primary
                                                        : Theme.of(context)
                                                              .colorScheme
                                                              .onSecondaryContainer
                                                              .withValues(
                                                                alpha: .4,
                                                              ),
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                              ),
                            ),

                            SizedBox(height: 20.h),
                          ],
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
}
