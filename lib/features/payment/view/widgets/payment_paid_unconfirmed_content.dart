import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Card charged but the order didn't confirm: points to support instead
/// of a retry, to avoid a double charge.
class PaymentPaidUnconfirmedContent extends StatelessWidget {
  const PaymentPaidUnconfirmedContent({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Fixed dark outcome: the open event's always-dark palette
    final m = context.eventMediaColors;
    final iconColor = m.statusWarningFg;

    return Container(
      width: double.infinity,
      color: m.bgSurfaceSunken,
      padding: EdgeInsets.fromLTRB(24.w, 0.h, 24.w, 32.h),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 90.r,
            height: 90.r,
            decoration: BoxDecoration(
              borderRadius: context.eventRadii.or(
                EventRadiusToken.full,
                fwz: 999,
              ),
              color: iconColor.withValues(alpha: 0.15),
            ),
            child: Center(
              child: PhosphorIcon(
                PhosphorIconsBold.warning,
                size: 40.r,
                color: iconColor,
              ),
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            l10n.paymentPaidUnconfirmedTitle,
            style: context.eventText
                .style(EventTextKind.displaySm)
                .copyWith(color: m.textPrimary),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 14.h),
          Text(
            l10n.paymentPaidUnconfirmedSubtitleLine1,
            style: context.eventText
                .style(EventTextKind.bodyMd)
                .copyWith(color: m.textSecondary),
            textAlign: TextAlign.center,
          ),
          Text(
            l10n.paymentPaidUnconfirmedSubtitleLine2,
            style: context.eventText
                .style(EventTextKind.bodyMd)
                .copyWith(color: m.textSecondary),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 36.h),
          CustomButton(
            text: l10n.paymentPaidUnconfirmedButton,
            buttonColor: iconColor,
            textColor: m.bgCanvas,
            onPressed: () => context.push(AppRoutes.helpCenter),
          ),
        ],
      ),
    );
  }
}
