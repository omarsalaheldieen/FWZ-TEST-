import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/app_safe_area.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Sheet showing a revealed CODE feature's code with a copy button.
class TicketCodeRevealSheet {
  /// [featureName] fills the "{name} Code" title (e.g. "Watch IT Code").
  static Future<void> show(
    BuildContext context, {
    required String featureName,
    required String code,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) =>
          _TicketCodeRevealBody(featureName: featureName, code: code),
    );
  }
}

class _TicketCodeRevealBody extends StatelessWidget {
  final String featureName;
  final String code;

  const _TicketCodeRevealBody({required this.featureName, required this.code});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = context.eventColorOr(
      (p) => p.bgCanvas,
      fwz: () => context.appColors.background,
    );
    final l10n = AppLocalizations.of(context)!;
    final accent = context.eventColorOr(
      (p) => p.actionPrimaryBg,
      fwz: () => context.appColors.accent,
    );
    final buttonTextColor = context.eventColorOr(
      (p) => p.textPrimary,
      fwz: () => context.appColors.ink,
    );

    return Container(
      padding: EdgeInsets.fromLTRB(
        24.w,
        12.h,
        24.w,
        24.h + AppSafeArea.bottomInset(context),
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: context.eventRadii.topOr(EventRadiusToken.xxxl, fwz: 24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(bottom: 12.h),
              decoration: BoxDecoration(
                color: context.eventColorOr(
                  (p) => p.borderDefault,
                  fwz: () => theme.colorScheme.outline,
                ),
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.full,
                  fwz: 999,
                ),
              ),
            ),
          ),

          SizedBox(height: 4.h),

          // Icon circle
          Center(
            child: Container(
              width: 96.r,
              height: 96.r,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.15),
                borderRadius: context.eventRadii.or(
                  EventRadiusToken.full,
                  fwz: 999,
                ),
              ),
              alignment: Alignment.center,
              child: PhosphorIcon(
                PhosphorIconsRegular.monitor,
                size: 60.r,
                color: accent,
              ),
            ),
          ),

          SizedBox(height: 20.h),

          Text(
            l10n.ticketFeatureCodeSheetTitleFor(featureName),
            textAlign: TextAlign.center,
            style: context.eventText.or(
              EventTextKind.titleLg,
              fwz: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                fontSize: 22.sp,
              ),
            ),
          ),

          SizedBox(height: 20.h),

          // Code box
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 12.w),
            decoration: BoxDecoration(
              color: context.eventColorOr(
                (p) => p.bgSurface,
                fwz: () => context.appColors.panel,
              ),
              border: Border.all(color: accent.withValues(alpha: 0.4)),
              borderRadius: context.eventRadii.or(EventRadiusToken.lg, fwz: 12),
            ),
            child: Text(
              code,
              textAlign: TextAlign.center,
              style: context.eventText
                  .or(
                    EventTextKind.labelLg,
                    fwz: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 16.sp,
                      letterSpacing: 1,
                      color: accent,
                    ),
                  )
                  ?.copyWith(color: accent),
            ),
          ),

          SizedBox(height: 16.h),

          // Copy Code, outlined as a secondary action
          CustomButton(
            text: l10n.ticketFeatureCodeCopyButton,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.ticketFeatureCodeCopied)),
                );
              }
            },
            buttonColor: Colors.transparent,
            textColor: buttonTextColor,
            borderColor: accent,
            height: 52,
          ),
        ],
      ),
    );
  }
}
