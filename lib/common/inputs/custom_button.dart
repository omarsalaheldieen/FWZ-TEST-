import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/fwz_spinner.dart';
import 'package:fwz/core/constants/app_colors.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:material_ui/material_ui.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isEnabled;
  final bool isLoading;

  /// Override the button background colour (e.g. red for destructive actions).
  /// When null, defaults to the theme primary colour.
  final Color? buttonColor;
  final Color? textColor;

  /// Spinner colour while loading; defaults to the content (text) colour.
  final Color? loaderColor;

  /// Optional border colour (e.g. the tinted "Remove" pill); null = none.
  final Color? borderColor;
  final double borderWidth;

  /// Content padding; null = ElevatedButton's default (~24 horizontal).
  /// Pass a smaller value on narrow buttons so labels don't truncate.
  final EdgeInsetsGeometry? padding;

  // Sizing and typography (design units; scaled internally)
  final double height;

  /// null = the event theme's `md` (12 on FWZ screens).
  final double? borderRadius;

  /// null = inherit titleMedium's size.
  final double? fontSize;
  final FontWeight fontWeight;

  /// null = inherit titleMedium's tracking.
  final double? letterSpacing;
  final double iconSize;

  /// Puts the icon before the text instead of after it.
  final bool iconLeading;
  final double iconGap;
  final double loaderSize;

  /// Font override (e.g. a display face); null = the theme's titleMedium.
  final String? fontFamily;
  final FontStyle? fontStyle;

  /// Sizes to its content instead of filling the available width.
  final bool shrinkWrap;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.icon,
    this.isEnabled = true,
    this.isLoading = false,
    this.buttonColor,
    this.textColor,
    this.loaderColor,
    this.borderColor,
    this.borderWidth = 1,
    this.padding,
    this.height = 48,
    this.borderRadius,
    this.fontSize,
    this.fontWeight = FontWeight.w600,
    this.letterSpacing,
    this.iconSize = 20,
    this.iconLeading = false,
    this.iconGap = 5,
    this.loaderSize = 38,
    this.fontFamily,
    this.fontStyle,
    this.shrinkWrap = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Loading is not disabled: a busy button keeps its colours and only
    // swaps in a spinner. Taps are blocked in both states.
    final bool isDisabled = !isEnabled;
    // Event themes: disabled and primary states from the theme tokens.
    final event = context.appColors.isFwz ? null : context.eventColors;

    final Color resolvedBg = isDisabled
        ? (context.eventColorOr((p) => p.actionDisabledBg, fwz: () => isDark ? AppColors.darkDisabled : AppColors.lightDisabledBG))
        : (buttonColor ?? context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => context.appColors.accent));

    final Color contentColor = isDisabled
        ? (context.eventColorOr((p) => p.textDisabled, fwz: () => isDark
                  ? AppColors.darkDisabledText
                  : AppColors.lightDisabledText))
        : (textColor ?? context.eventColorOr((p) => p.textOnPrimary, fwz: () => context.appColors.onAccent));

    final Color? resolvedBorder = isDisabled && event != null
        ? event.borderSubtle
        : borderColor ??
              (event != null && buttonColor == null
                  ? event.actionPrimaryBorder
                  : null);

    // Event themes: the button kind nearest the requested size.
    final size = fontSize ?? 16;
    final kind = size >= 15
        ? EventTextKind.buttonLg
        : size >= 13
        ? EventTextKind.buttonMd
        : EventTextKind.buttonSm;
    final label = Text(
      text,
      style: context.eventText.or(kind, fwz: Theme.of(context).textTheme.titleMedium?.copyWith(
        color: contentColor,
        fontWeight: fontWeight,
        fontSize: fontSize?.sp,
        letterSpacing: letterSpacing,
        fontFamily: fontFamily,
        fontStyle: fontStyle,
        // Arabic glyphs when the display face has none.
        fontFamilyFallback: fontFamily == null ? null : const ['Cairo'],
      ))?.copyWith(color: contentColor),
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    // Flexible needs a bounded width, which a shrink-wrapped button lacks.
    final textWidget = shrinkWrap ? label : Flexible(child: label);

    // Default the spinner to the content colour so it contrasts with the bg.
    final Color resolvedLoaderColor = loaderColor ?? contentColor;

    return SizedBox(
      width: shrinkWrap ? null : double.infinity,
      height: height.h,
      child: ElevatedButton(
        onPressed: (isDisabled || isLoading) ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: resolvedBg,
          disabledBackgroundColor: resolvedBg,
          elevation: 0,
          padding: padding,
          side: resolvedBorder != null
              ? BorderSide(color: resolvedBorder, width: borderWidth)
              : BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: borderRadius != null
                ? BorderRadius.circular(borderRadius!.r)
                : context.eventRadii.or(EventRadiusToken.md, fwz: 12),
          ),
        ),
        child: isLoading
            ? FwzSpinner(size: loaderSize.r, color: resolvedLoaderColor)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null && iconLeading) ...[
                    Icon(icon, color: contentColor, size: iconSize.r),
                    SizedBox(width: iconGap.w),
                  ],
                  textWidget,
                  if (icon != null && !iconLeading) ...[
                    SizedBox(width: iconGap.w),
                    Icon(icon, color: contentColor, size: iconSize.r),
                  ],
                ],
              ),
      ),
    );
  }
}
