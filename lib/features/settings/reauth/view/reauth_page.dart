import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/inputs/custom_text_field.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/settings/reauth/view_model/reauth_view_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Password re-entry for FORBIDDEN_REAUTH_REQUIRED. Pops true on success,
/// false or null when cancelled.
class ReauthPage extends StatelessWidget {
  const ReauthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ReauthViewModel(),
      child: const _ReauthView(),
    );
  }
}

class _ReauthView extends StatelessWidget {
  const _ReauthView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReauthViewModel>();
    final ui = vm.getUiModel(context);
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
                      onPressed: () => Navigator.of(context).pop(false),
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
                    SizedBox(width: 8.w),
                    Text(
                      ui.pageTitle,
                      style: context.eventText.or(
                        EventTextKind.labelLg,
                        fwz: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Body
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 8.h),

                      // Lock icon and subtitle
                      Center(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 28.r,
                              backgroundColor: context.eventColorOr(
                                (p) => p.actionPrimaryBg,
                                fwz: () => theme.colorScheme.primary,
                              ),
                              child: PhosphorIcon(
                                PhosphorIconsBold.lock,
                                color: context.eventColorOr(
                                  (p) => p.textOnPrimary,
                                  fwz: () => theme.colorScheme.onSurface,
                                ),
                                size: 24.r,
                              ),
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              ui.subtitle,
                              textAlign: TextAlign.center,
                              style: context.eventText
                                  .or(
                                    EventTextKind.bodyLg,
                                    fwz: theme.textTheme.titleMedium?.copyWith(
                                      color: context.eventColorOr(
                                        (p) => p.textSecondary,
                                        fwz: () => theme
                                            .colorScheme
                                            .onSecondaryContainer,
                                      ),
                                      fontWeight: FontWeight.w400,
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
                          ],
                        ),
                      ),

                      SizedBox(height: 32.h),

                      // Password field
                      CustomTextField(
                        label: ui.passwordLabel,
                        hint: ui.passwordHint,
                        icon: PhosphorIconsRegular.lock,
                        controller: vm.passwordController,
                        isPassword: true,
                        validator: (_) => vm.passwordError,
                      ),

                      const Spacer(),

                      // Confirm button
                      CustomButton(
                        text: ui.buttonLabel,
                        isLoading: vm.isLoading,
                        isEnabled: !vm.isLoading,
                        onPressed: () async {
                          final success = await vm.verify(context);
                          if (success && context.mounted) {
                            Navigator.of(context).pop(true);
                          }
                        },
                      ),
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
