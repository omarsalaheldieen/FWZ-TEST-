import 'package:flutter/gestures.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/top_actions.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/features/auth/verification/select_verification/model/select_verification_model.dart';
import 'package:fwz/features/auth/verification/select_verification/view/verification_option_card.dart';
import 'package:fwz/features/auth/verification/select_verification/view_model/select_verification_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  late VerificationViewModel vm;

  @override
  void initState() {
    super.initState();
    vm = VerificationViewModel();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      vm.loadVerificationMethods();
      vm.restoreCooldown(); // Re-lock button if cooldown is still active
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: vm,
      child: Scaffold(
        body: Consumer<VerificationViewModel>(
          builder: (context, vm, _) {
            final ui = vm.getUiModel(context);

            // Show loader if methods not loaded
            if (vm.methods.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            return Column(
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
                          SizedBox(height: 24.h),
                          Text(
                            ui.verificationCode,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            ui.verificationSubtitle,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSecondaryContainer,
                                  fontWeight: FontWeight.w400,
                                ),
                          ),
                          SizedBox(height: 30.h),

                          // Verification methods
                          ...vm.methods.map(
                            (method) => Padding(
                              padding: EdgeInsets.only(bottom: 16.h),
                              child: VerificationOptionCard(
                                method: method,
                                title: method.type == VerificationType.email
                                    ? ui.email
                                    : ui.mobileNumber,
                                onTap: () => vm.selectMethod(method.type),
                              ),
                            ),
                          ),

                          SizedBox(height: 20.h),

                          // Error message (rate limit or network)
                          if (vm.hasError && vm.errorMessage != null)
                            Padding(
                              padding: EdgeInsets.only(bottom: 12.h),
                              child: Text(
                                vm.errorMessage!,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: Colors.red),
                              ),
                            ),

                          // Cooldown countdown
                          if (vm.timerActive)
                            Padding(
                              padding: EdgeInsets.only(bottom: 12.h),
                              child: Text(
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
                            ),

                          SizedBox(
                            width: double.infinity,
                            height: 50.h,
                            child: CustomButton(
                              text: ui.send,
                              isLoading: vm.isLoading,
                              isEnabled: !vm.isLoading && !vm.timerActive,
                              onPressed: () => vm.sendCode(context),
                            ),
                          ),
                          SizedBox(height: 20.h),
                        ],
                      ),
                    ),
                  ),
                ),
                Container(
                  color: Theme.of(
                    context,
                  ).bottomNavigationBarTheme.backgroundColor,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 1.5,
                        color: Theme.of(context).colorScheme.outline,
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                          top: 16.h,
                          bottom: MediaQuery.of(context).padding.bottom + 16.h,
                        ),
                        child: Column(
                          children: [
                            Text.rich(
                              TextSpan(
                                text: '${ui.needHelp} ',
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSecondaryContainer,
                                    ),
                                children: [
                                  TextSpan(
                                    text: ui.contactSupport,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                        ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        context.push(AppRoutes.helpCenter);
                                      },
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 8.h),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
