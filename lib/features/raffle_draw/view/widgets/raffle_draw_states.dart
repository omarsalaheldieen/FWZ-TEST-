import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Muted centered message for an empty list.
class RaffleDrawEmptyState extends StatelessWidget {
  final String message;
  const RaffleDrawEmptyState({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 32.h),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13.sp, color: context.appColors.hint),
        ),
      ),
    );
  }
}

/// Centered message with an optional "Try again" button.
class RaffleDrawCenteredMessage extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const RaffleDrawCenteredMessage({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = context.appColors.ink;
    final accent = Theme.of(context).colorScheme.primary;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14.sp, color: textColor),
            ),
            if (onRetry != null) ...[
              SizedBox(height: 12.h),
              TextButton(
                onPressed: onRetry,
                child: Text(
                  AppLocalizations.of(context)!.commonTryAgain,
                  style: TextStyle(color: accent),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
