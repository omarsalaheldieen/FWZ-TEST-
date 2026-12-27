import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Tells the user a code-push patch is downloaded and how to apply it.
/// [critical] makes it non-dismissible.
class CodePushUpdateSheet extends StatelessWidget {
  const CodePushUpdateSheet._({
    required this.critical,
    required this.canRestart,
    required this.onRestart,
  });

  final bool critical;

  /// Android relaunches in-app; iOS asks the user to reopen.
  final bool canRestart;
  final Future<void> Function() onRestart;

  static Future<void> show(
    BuildContext context, {
    required bool critical,
    required bool canRestart,
    required Future<void> Function() onRestart,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: !critical,
      enableDrag: !critical,
      backgroundColor: Colors.transparent,
      builder: (_) => CodePushUpdateSheet._(
        critical: critical,
        canRestart: canRestart,
        onRestart: onRestart,
      ),
    );
  }

  String _body(AppLocalizations l10n) {
    if (critical) {
      return canRestart
          ? l10n.codePushRequiredBodyRestart
          : l10n.codePushRequiredBodyReopen;
    }
    return canRestart
        ? l10n.codePushReadyBodyRestart
        : l10n.codePushReadyBodyReopen;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final accent = context.eventColorOr(
      (p) => p.actionPrimaryBg,
      fwz: () => theme.colorScheme.primary,
    );
    // Darker accent in light mode so it stays legible.
    final accentText = isDark
        ? accent
        : context.eventColorOr(
            (p) => p.actionPrimaryBg,
            fwz: () => theme.colorScheme.secondary,
          );
    final mutedColor = context.eventColorOr(
      (p) => p.textSecondary,
      fwz: () => theme.colorScheme.onSecondaryContainer,
    );
    final laterColor = context.eventColorOr(
      (p) => p.textPrimary,
      fwz: () => theme.colorScheme.onSecondaryContainer,
    );

    return PopScope(
      canPop: !critical,
      child: Container(
        padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 0),
        decoration: BoxDecoration(
          color: context.eventColorOr(
            (p) => p.bgCanvas,
            fwz: () => theme.scaffoldBackgroundColor,
          ),
          borderRadius: context.eventRadii.topOr(EventRadiusToken.xxl, fwz: 24),
        ),
        child: AppSafeArea(
          top: true,
          pinnedButton: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              if (!critical)
                Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: context.eventColorOr(
                      (p) => p.borderDefault,
                      fwz: () => theme.colorScheme.outline,
                    ),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              SizedBox(height: 24.h),

              // Icon badge
              Container(
                width: 96.r,
                height: 96.r,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: context.eventRadii.or(
                    EventRadiusToken.full,
                    fwz: 999,
                  ),
                ),
                child: Center(
                  child: PhosphorIcon(
                    PhosphorIconsBold.arrowsClockwise,
                    size: 56.r,
                    color: accentText,
                  ),
                ),
              ),
              SizedBox(height: 20.h),

              Text(
                critical ? l10n.codePushRequiredTitle : l10n.codePushReadyTitle,
                textAlign: TextAlign.center,
                style: context.eventText
                    .or(
                      EventTextKind.displaySm,
                      fwz: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        fontSize: 26.sp,
                        color: isDark
                            ? AppColors.darkText
                            : const Color(0xFF0C0C1C),
                      ),
                    )
                    ?.copyWith(
                      color: context.eventColorOr(
                        (p) => p.textPrimary,
                        fwz: () => isDark
                            ? AppColors.darkText
                            : const Color(0xFF0C0C1C),
                      ),
                    ),
              ),
              SizedBox(height: 8.h),

              Text(
                _body(l10n),
                textAlign: TextAlign.center,
                style: context.eventText
                    .or(
                      EventTextKind.bodyLg,
                      fwz: theme.textTheme.bodyMedium?.copyWith(
                        color: mutedColor,
                        fontSize: 16.sp,
                        height: 1.5,
                      ),
                    )
                    ?.copyWith(color: mutedColor),
              ),
              SizedBox(height: 28.h),

              // Actions
              if (canRestart)
                CustomButton(
                  text: l10n.codePushRestartNow,
                  icon: PhosphorIconsBold.arrowsClockwise,
                  onPressed: onRestart,
                )
              else if (!critical)
                CustomButton(
                  text: l10n.codePushGotIt,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              if (canRestart && !critical) ...[
                SizedBox(height: 4.h),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    l10n.codePushLater,
                    style: context.eventText
                        .or(
                          EventTextKind.buttonMd,
                          fwz: theme.textTheme.labelLarge?.copyWith(
                            color: laterColor,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                        ?.copyWith(color: laterColor),
                  ),
                ),
              ],
              SizedBox(height: 10.h),
            ],
          ),
        ),
      ),
    );
  }
}
