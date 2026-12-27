import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Shown after a login that restored the account (navigation already done).
Future<void> showAccountRestoredSheet(
  BuildContext context, {
  required VoidCallback onGetStarted,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    isDismissible: false,
    enableDrag: false,
    builder: (_) => _AccountRestoredSheet(onGetStarted: onGetStarted),
  );
}

class _AccountRestoredSheet extends StatelessWidget {
  final VoidCallback onGetStarted;
  const _AccountRestoredSheet({required this.onGetStarted});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderColor = context
        .eventColorOr(
          (p) => p.borderDefault,
          fwz: () => theme.colorScheme.outline,
        )
        .withValues(alpha: 0.4);
    final primary = context.eventColorOr(
      (p) => p.actionPrimaryBg,
      fwz: () => theme.colorScheme.primary,
    );
    final l10n = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: context.eventColorOr(
          (p) => p.bgCanvas,
          fwz: () => theme.scaffoldBackgroundColor,
        ),
        borderRadius: context.eventRadii.topOr(EventRadiusToken.xxl, fwz: 24),
        border: Border(top: BorderSide(color: borderColor, width: 1)),
      ),
      padding: EdgeInsets.only(
        left: 25.w,
        right: 25.w,
        top: 12.h,
        // Keyboard inset only; AppSafeArea handles the bottom clearance.
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: AppSafeArea(
        top: true,
        pinnedButton: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(bottom: 12.h),
              decoration: BoxDecoration(
                color: context
                    .eventColorOr(
                      (p) => p.textSecondary,
                      fwz: () => theme.colorScheme.onSecondaryContainer,
                    )
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),

            SizedBox(height: 24.h),

            // Green success icon circle
            Container(
              width: 96.r,
              height: 96.r,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.12),
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.full,
                  fwz: 999,
                ),
              ),
              child: Center(
                child: PhosphorIcon(
                  PhosphorIconsBold.checkCircle,
                  size: 52.r,
                  color: primary,
                ),
              ),
            ),

            SizedBox(height: 24.h),

            // Title
            Text(
              l10n.accountRestoredTitle,
              textAlign: TextAlign.center,
              style: context.eventText.or(
                EventTextKind.displaySm,
                fwz: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: 24.sp,
                  height: 1.3,
                ),
              ),
            ),

            SizedBox(height: 10.h),

            // Description
            Text(
              l10n.accountRestoredDescription,
              textAlign: TextAlign.center,
              style: context.eventText
                  .or(
                    EventTextKind.bodyMd,
                    fwz: theme.textTheme.bodyMedium?.copyWith(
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

            SizedBox(height: 32.h),

            // Get Started button
            SizedBox(
              width: double.infinity,
              height: 52.h,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  onGetStarted();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: context.eventColorOr(
                    (p) => p.textOnPrimary,
                    fwz: () => Colors.white,
                  ),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: context.eventRadii.or(
                      EventRadiusToken.md,
                      fwz: 14,
                    ),
                  ),
                ),
                child: Text(
                  l10n.accountRestoredButton,
                  style: context.eventText
                      .or(
                        EventTextKind.buttonLg,
                        fwz: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                      ?.copyWith(
                        color: context.eventColorOr(
                          (p) => p.textOnPrimary,
                          fwz: () => theme.colorScheme.onSurface,
                        ),
                      ),
                ),
              ),
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }
}
