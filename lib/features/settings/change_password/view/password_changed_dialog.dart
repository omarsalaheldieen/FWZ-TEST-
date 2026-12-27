import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// "Password changed" bottom sheet with a Go to Sign In button.
class PasswordChangedBottomSheet extends StatelessWidget {
  final VoidCallback onGoToSignIn;

  const PasswordChangedBottomSheet({super.key, required this.onGoToSignIn});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final event = context.appColors.isFwz ? null : context.eventColors;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Main card
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(32.w, 32.h, 32.w, 32.h),
            decoration: BoxDecoration(
              color: context.eventColorOr(
                (p) => p.bgCanvas,
                fwz: () => theme.scaffoldBackgroundColor,
              ),
              borderRadius: context.eventRadii.topOr(
                EventRadiusToken.xxl,
                fwz: 24,
              ),
              border: event == null
                  ? null
                  : Border(
                      top: BorderSide(color: event.borderDefault),
                      left: BorderSide(color: event.borderDefault),
                      right: BorderSide(color: event.borderDefault),
                    ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Success icon
                Center(
                  child: SvgPicture.asset(
                    'assets/images/Icons/pass_changed.svg',
                    width: 100,
                    height: 100,
                    colorFilter: ColorFilter.mode(
                      context.eventColorOr(
                        (p) => p.statusSuccessFg,
                        fwz: () => theme.colorScheme.primary,
                      ),
                      BlendMode.srcIn,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Title
                Text(
                  l.changePasswordSuccessTitle,
                  textAlign: TextAlign.center,
                  style: context.eventText.or(
                    EventTextKind.displayMd,
                    fwz: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      fontSize: 28.sp,
                      height: 1.3,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Subtitle
                Text(
                  l.changePasswordSuccessSubtitle,
                  textAlign: TextAlign.center,
                  style: context.eventText
                      .or(
                        EventTextKind.bodyLg,
                        fwz: theme.textTheme.titleMedium?.copyWith(
                          color: context.eventColorOr(
                            (p) => p.textSecondary,
                            fwz: () => theme.colorScheme.onSecondaryContainer,
                          ),
                          fontWeight: FontWeight.w400,
                          height: 1.6,
                        ),
                      )
                      ?.copyWith(
                        color: context.eventColorOr(
                          (p) => p.textSecondary,
                          fwz: () => theme.colorScheme.onSecondaryContainer,
                        ),
                      ),
                ),

                const SizedBox(height: 32),

                // Go to Sign In button
                SizedBox(
                  width: double.infinity,
                  child: CustomButton(
                    text: l.changePasswordGoToSignIn,
                    isLoading: false,
                    isEnabled: true,
                    buttonColor: event?.statusSuccessFg,
                    textColor: event?.textOnStatus,
                    onPressed: onGoToSignIn,
                  ),
                ),

                // Bottom safe-area spacing (16 when there is none)
                SizedBox(
                  height: MediaQuery.of(context).padding.bottom > 0
                      ? MediaQuery.of(context).padding.bottom
                      : 16,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
