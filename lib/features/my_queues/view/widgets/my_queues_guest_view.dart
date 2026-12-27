import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/auth_gate.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Queue tab for guests: why to sign in and a Login / Register button
/// that returns to this event. Nothing is fetched.
class MyQueuesGuestView extends StatelessWidget {
  const MyQueuesGuestView({super.key});

  @override
  Widget build(BuildContext context) {
    // Icon brand/blue, start glow tint/blue
    final p = context.eventColors;
    final l10n = AppLocalizations.of(context)!;
    final ink = context.eventColors.textPrimary;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return Stack(
      children: [
        // Ambient glows: accent top-end, blue mid-start.
        PositionedDirectional(
          top: 80.h,
          end: -60.w,
          child: _Glow(
            color: context.eventColors.actionPrimaryBg.withValues(alpha: 0.16),
            size: 220,
          ),
        ),
        PositionedDirectional(
          top: 260.h,
          start: -70.w,
          child: _Glow(color: p.bgSecondarySubtle.withValues(alpha: 0.34), size: 240),
        ),
        Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 26.w, vertical: 40.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PhosphorIcon(
                  PhosphorIconsFill.usersFour,
                  size: 101.r,
                  color: p.actionSecondaryFg,
                ),
                SizedBox(height: 18.h),
                Text(
                  l10n.myQueuesGuestTitle.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: context.eventText.style(EventTextKind.displayLg).copyWith(color: ink),
                ),
                SizedBox(height: 18.h),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 290.w),
                  child: Text(
                    l10n.myQueuesGuestMessage,
                    textAlign: TextAlign.center,
                    style: context.eventText.style(EventTextKind.bodyLg).copyWith(color: ink.withValues(alpha: 0.6)),
                  ),
                ),
                SizedBox(height: 18.h),
                CustomButton(
                  text: l10n.homeLoginRegister.toUpperCase(),
                  icon: PhosphorIconsBold.userCircle,
                  iconLeading: true,
                  iconGap: 9,
                  height: 54,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: rtl ? 0 : 1.4,
                  onPressed: () => AuthGate.openLogin(context),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Soft radial glow (radial gradient fading out at 62%).
class _Glow extends StatelessWidget {
  final Color color;
  final double size;

  const _Glow({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size.r,
        height: size.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
            stops: const [0, 0.62],
          ),
        ),
      ),
    );
  }
}
