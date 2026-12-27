import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/fwz_spinner.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Outlined "Pay with Valu" pill shared by cart and ticket upgrade.
class PayWithValuButton extends StatelessWidget {
  final bool isDisabled;
  final bool isLoading;
  final VoidCallback onPressed;

  const PayWithValuButton({
    super.key,
    required this.isDisabled,
    this.isLoading = false,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final primary = context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => theme.colorScheme.primary);
    final isDark = theme.brightness == Brightness.dark;
    return Opacity(
      opacity: isDisabled && !isLoading ? 0.5 : 1,
      child: InkWell(
        borderRadius: context.eventRadii.or(EventRadiusToken.lg, fwz: 12),
        onTap: (isDisabled || isLoading) ? null : onPressed,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 16.w),
          decoration: BoxDecoration(
            border: Border.all(color: primary, width: 1),
            borderRadius: context.eventRadii.or(EventRadiusToken.lg, fwz: 12),
          ),
          child: isLoading
              ? Padding(
                  padding: EdgeInsets.symmetric(vertical: 6.h),
                  child: Center(
                    child: FwzSpinner(size: 28.r, color: primary),
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l10n.cartPayWithValuLabel,
                          style: context.eventText.or(EventTextKind.buttonLg, fwz: theme.textTheme.titleMedium?.copyWith(
                            color: context.eventColorOr((p) => p.textSecondary, fwz: () => theme.colorScheme.onSecondaryContainer),
                          ))?.copyWith(color: context.eventColorOr((p) => p.textSecondary, fwz: () => theme.colorScheme.onSecondaryContainer)),
                        ),
                        SizedBox(width: 8.w),
                        Image.asset(
                          isDark
                              ? 'assets/images/valuDark.png'
                              : 'assets/images/valuLight.png',
                          height: 30.h,
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      l10n.cartPayWithValuMoneyback,
                      style: context.eventText.or(EventTextKind.metaMedium, fwz: theme.textTheme.bodySmall?.copyWith(
                        color: context.eventColorOr((p) => p.textSecondary, fwz: () => theme.colorScheme.onSecondaryContainer),
                        fontWeight: FontWeight.w600,
                        fontSize: 10.sp,
                        letterSpacing: 0,
                      ))?.copyWith(color: context.eventColorOr((p) => p.textSecondary, fwz: () => theme.colorScheme.onSecondaryContainer)),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
