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

/// Colours of a staff scan result sheet for one outcome.
class ScanResultPalette {
  final Color accent;
  final Color bar;
  final Color sheetBg;
  final Color cardBg;
  final Color cardBorder;
  final Color label;
  final Color value;

  const ScanResultPalette._({
    required this.accent,
    required this.bar,
    required this.sheetBg,
    required this.cardBg,
    required this.cardBorder,
    required this.label,
    required this.value,
  });

  /// Success: green ripple and bar; failure: red.
  factory ScanResultPalette.of(
    BuildContext context, {
    required bool isSuccess,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ScanResultPalette._(
      accent: context.eventColorOr(
        (p) => isSuccess ? p.statusSuccessFg : p.statusDangerFg,
        fwz: () => isSuccess
            ? AppColors.lightSecondaryPrimary
            : AppColors.scanErrorFg,
      ),
      bar: context.eventColorOr(
        (p) => isSuccess ? p.statusSuccessFg : p.statusDangerFg,
        fwz: () => isSuccess ? AppColors.lightPrimary : AppColors.scanErrorFg,
      ),
      sheetBg: context.eventColorOr(
        (p) => p.bgCanvas,
        fwz: () => isDark ? AppColors.darkBg : Colors.white,
      ),
      cardBg: context.eventColorOr(
        (p) => p.bgSurface,
        fwz: () => isDark
            ? AppColors.darkSecondaryContainer
            : AppColors.bgLightSecondary,
      ),
      cardBorder: context.eventColorOr((p) => p.borderDefault, fwz: () => isDark
          ? AppColors.darkBorderColor
          : AppColors.lightBorderColor),
      label: context.eventColorOr((p) => p.textSecondary, fwz: () => isDark ? AppColors.darkSubText : AppColors.lightSubText),
      value: context.eventColorOr((p) => p.textPrimary, fwz: () => isDark ? AppColors.darkText : AppColors.lightText),
    );
  }
}

/// Staff scan result sheet: ripple icon, uppercase headline, message, an
/// optional detail [card] and Next Scan.
class ScanResultShell extends StatelessWidget {
  final bool isSuccess;
  final String title;
  final String subtitle;
  final Widget? card;

  const ScanResultShell({
    super.key,
    required this.isSuccess,
    required this.title,
    required this.subtitle,
    this.card,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;
    final palette = ScanResultPalette.of(context, isSuccess: isSuccess);

    return Container(
      decoration: BoxDecoration(
        color: palette.sheetBg,
        borderRadius: context.eventRadii.topOr(EventRadiusToken.xxl, fwz: 24),
      ),
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        top: 12.h,
        // AppSafeArea (pinnedButton) adds the home-indicator inset
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: AppSafeArea(
        pinnedButton: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(bottom: 20.h),
              decoration: BoxDecoration(
                color: context.eventColorOr((p) => p.textSecondary, fwz: () => theme.colorScheme.onSecondaryContainer),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            _RippleIcon(
              accentColor: palette.accent,
              isSuccess: isSuccess,
              icon: isSuccess
                  ? PhosphorIconsBold.checkCircle
                  : PhosphorIconsBold.xCircle,
            ),
            SizedBox(height: 20.h),
            Text(
              title.toUpperCase(),
              textAlign: TextAlign.center,
              style: context.eventText.or(EventTextKind.displaySm, fwz: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                fontSize: 22.sp,
                letterSpacing: 0.2,
              )),
            ),
            SizedBox(height: 6.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: context.eventText.or(EventTextKind.bodyMd, fwz: theme.textTheme.bodyMedium?.copyWith(
                color: palette.label,
                height: 1.5,
              ))?.copyWith(color: palette.label),
            ),
            SizedBox(height: 20.h),
            ?card,
            SizedBox(height: 24.h),
            // Brand green on both outcomes (a neutral action)
            CustomButton(
              text: l10n.scanResultNextButton,
              buttonColor: context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => theme.colorScheme.primary),
              textColor: context.eventColorOr((p) => p.textPrimary, fwz: () => isDark ? AppColors.lightText : AppColors.darkText),
              onPressed: () => Navigator.of(context).pop(),
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }
}

/// Concentric rings behind the result icon (0.08/0.14 for success,
/// 0.06/0.10 for failure; solid center).
class _RippleIcon extends StatelessWidget {
  final Color accentColor;
  final bool isSuccess;
  final IconData icon;

  const _RippleIcon({
    required this.accentColor,
    required this.isSuccess,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final outerOpacity = isSuccess ? 0.08 : 0.06;
    final midOpacity = isSuccess ? 0.14 : 0.10;

    return SizedBox(
      width: 110.r,
      height: 110.r,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 110.r,
            height: 110.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accentColor.withValues(alpha: outerOpacity),
            ),
          ),
          Container(
            width: 80.r,
            height: 80.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accentColor.withValues(alpha: midOpacity),
            ),
          ),
          Container(
            width: 50.r,
            height: 50.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accentColor,
            ),
            child: Icon(
              icon,
              color: context.eventColorOr(
                (p) => p.textOnStatus,
                fwz: () => Colors.white,
              ),
              size: 30.r,
            ),
          ),
        ],
      ),
    );
  }
}

/// Detail card chrome: border and a 4px coloured left bar.
class ScanResultCardShell extends StatelessWidget {
  final Color barColor;
  final Color cardBg;
  final Color cardBorder;
  final Widget child;

  const ScanResultCardShell({
    super.key,
    required this.barColor,
    required this.cardBg,
    required this.cardBorder,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardBg,
        border: Border.all(color: cardBorder),
        borderRadius: context.eventRadii.or(EventRadiusToken.xl, fwz: 16),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4.w, color: barColor),
            Expanded(
              child: Padding(padding: EdgeInsets.all(16.w), child: child),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small label over a bold value inside a scan result card.
class ScanResultDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color labelColor;
  final Color valueColor;

  const ScanResultDetailRow({
    super.key,
    required this.label,
    required this.value,
    required this.labelColor,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.eventText.or(EventTextKind.bodySm, fwz: TextStyle(color: labelColor, fontSize: 11.sp)).copyWith(color: labelColor),
        ),
        SizedBox(height: 2.h),
        Text(
          value,
          style: context.eventText.or(EventTextKind.labelLg, fwz: TextStyle(
            color: valueColor,
            fontSize: 14.sp,
            fontWeight: FontWeight.w900,
          )).copyWith(color: valueColor),
        ),
      ],
    );
  }
}
