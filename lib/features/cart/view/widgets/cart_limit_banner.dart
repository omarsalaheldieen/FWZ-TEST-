import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// "Cart limit reached" banner with Manage Tickets / Check Out buttons.
class CartLimitBanner extends StatelessWidget {
  final VoidCallback onDismiss;
  final VoidCallback onCheckOut;

  const CartLimitBanner({
    super.key,
    required this.onDismiss,
    required this.onCheckOut,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;
    // Danger state of the open event's palette, light and dark
    final errorRed = p.statusDangerFg; // stroke + icon + filled button
    final textRed = p.statusDangerFg; // all text

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: p.statusDangerBg,
        borderRadius: context.eventRadii.xl,
        border: Border.all(color: errorRed, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icon
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: p.statusDangerBg,
              borderRadius: context.eventRadii.md,
            ),
            child: Center(
              child: PhosphorIcon(
                PhosphorIconsBold.xCircle,
                size: 24.r,
                color: errorRed,
              ),
            ),
          ),
          SizedBox(height: 8.h),

          // Title + body
          Text(
            l10n.errorCartLimitReached,
            textAlign: TextAlign.center,
            style: context.eventText.style(EventTextKind.labelMd).copyWith(color: textRed),
          ),
          SizedBox(height: 8.h),
          Text(
            l10n.errorCartLimitReachedBody,
            textAlign: TextAlign.center,
            style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: textRed),
          ),
          SizedBox(height: 8.h),

          // Buttons
          Row(
            children: [
              // Outlined — "Manage Tickets"
              Expanded(
                child: SizedBox(
                  height: 48.h,
                  child: OutlinedButton(
                    onPressed: onDismiss,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: errorRed, width: 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: context.eventRadii.md,
                      ),
                      foregroundColor: errorRed,
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                    ),
                    child: Text(
                      l10n.cartLimitManageTickets,
                      style: context.eventText.style(EventTextKind.labelMd).copyWith(color: errorRed),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 16.w),
              // Filled — "Check Out"
              Expanded(
                child: SizedBox(
                  height: 48.h,
                  child: ElevatedButton(
                    onPressed: onCheckOut,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: errorRed,
                      foregroundColor: context.eventColors.textOnStatus,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: context.eventRadii.md,
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                    ),
                    child: Text(
                      l10n.cartLimitCheckOut,
                      style: context.eventText.style(EventTextKind.buttonMd).copyWith(color: context.eventColors.textOnStatus),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
