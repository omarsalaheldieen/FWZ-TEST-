import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/auth_gate.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Guest-only prompt on the event page in place of the account sections
/// (activations, quests, leaderboard, raffles).
class GuestUnlockCard extends StatelessWidget {
  const GuestUnlockCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.eventColors;
    final l10n = AppLocalizations.of(context)!;
    final primary = context.eventColors.actionPrimaryBg;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: context.eventColors.bgSurface,
          borderRadius: context.eventRadii.xl,
          border: Border.all(color: primary.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44.r,
                  height: 44.r,
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    PhosphorIconsBold.lockKeyOpen,
                    size: 22.r,
                    color: primary,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    l10n.guestUnlockTitle,
                    style: context.eventText.style(EventTextKind.labelLg),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Text(
              l10n.guestUnlockMessage,
              style: context.eventText.style(EventTextKind.bodyMd).copyWith(color: context.eventColors.textSecondary),
            ),
            SizedBox(height: 14.h),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: l10n.authGateLogin,
                    height: 44,
                    onPressed: () => AuthGate.openLogin(context),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: CustomButton(
                    text: l10n.authGateSignup,
                    height: 44,
                    buttonColor: Colors.transparent,
                    textColor: c.textPrimary,
                    borderColor: context.eventColors.borderDefault,
                    onPressed: () => AuthGate.openSignup(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
