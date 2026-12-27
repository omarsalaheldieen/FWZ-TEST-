
import 'dart:math' as math;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/routing/auth_gate.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/features/home/view/pages/profile/profile_view_model.dart';
import 'package:fwz/features/home/view/pages/profile/widgets/back_to_fwz_card.dart';
import 'package:fwz/features/home/view/pages/profile/widgets/profile_ambient_glow.dart';
import 'package:fwz/features/home/view/pages/profile/widgets/profile_settings_sections.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// More tab for guests: welcome header, login/register, back to the
/// events home, app settings and the support pages.
class ProfileGuestView extends StatelessWidget {
  /// "Back to FWZ" card; off on the events home.
  final bool showBackToFwz;

  const ProfileGuestView({super.key, this.showBackToFwz = true});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileViewModel>();
    final l10n = AppLocalizations.of(context)!;
    final border = context.eventColorOr((p) => p.borderDefault, fwz: () => Theme.of(context).colorScheme.outline);
    final iconColor = context.eventColorOr((p) => p.textSecondary, fwz: () => context.appColors.inkMuted);
    final gap = SizedBox(height: 14.h);

    return Scaffold(
      backgroundColor: context.eventColorOr((p) => p.bgCanvas, fwz: () => Theme.of(context).scaffoldBackgroundColor),
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ProfileAmbientGlow(),
            SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 40.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _GuestHeader(
                    glyph: context.eventColorOr((p) => p.textTertiary, fwz: () => context.appColors.hint),
                    ring: context.eventColorOr((p) => p.borderStrong, fwz: () => context.appColors.borderStrong),
                    fill: context.eventColorOr((p) => p.bgSurface, fwz: () => context.appColors.card),
                  ),
                  gap,
                  CustomButton(
                    text: l10n.guestLoginRegisterCta,
                    onPressed: () => AuthGate.openLogin(context),
                    height: 52,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                  gap,
                  if (showBackToFwz) ...[
                    BackToFwzCard(onTap: () => context.go(AppRoutes.home)),
                    gap,
                  ],

                  ProfileSettingsSections(
                    vm: vm,
                    iconColor: iconColor,
                    border: border,
                    signedIn: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dashed 64 avatar with a user glyph, "WELCOME, GUEST" and a hint line.
class _GuestHeader extends StatelessWidget {
  final Color glyph;
  final Color ring;
  final Color fill;

  const _GuestHeader({
    required this.glyph,
    required this.ring,
    required this.fill,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final size = 64.r;

    return Row(
      children: [
        CustomPaint(
          painter: _DashedCirclePainter(color: ring),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
            child: Center(
              child: PhosphorIcon(
                PhosphorIconsRegular.user,
                size: 30.r,
                color: glyph,
              ),
            ),
          ),
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.profileGuestWelcome.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.eventText.or(EventTextKind.buttonLg, fwz: theme.textTheme.displaySmall
                    ?.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                      fontStyle: FontStyle.normal,
                      height: 22 / 18,
                      color: context.eventColorOr((p) => p.textPrimary, fwz: () => Theme.of(context).colorScheme.onPrimary),
                    ))?.copyWith(color: context.eventColorOr((p) => p.textPrimary, fwz: () => Theme.of(context).colorScheme.onPrimary)),
              ),
              SizedBox(height: 2.h),
              Text(
                l10n.profileGuestSubtitle,
                style: context.eventText.or(EventTextKind.bodySmLoose, fwz: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 12.5.sp,
                  color: context.eventColorOr((p) => p.textSecondary, fwz: () => Theme.of(context).colorScheme.onSecondaryContainer),
                ))?.copyWith(color: context.eventColorOr((p) => p.textTertiary, fwz: () => Theme.of(context).colorScheme.onSecondaryContainer)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 1.5px circle outline, 4 on / 3 off.
class _DashedCirclePainter extends CustomPainter {
  final Color color;

  const _DashedCirclePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 1.5;
    final radius = size.shortestSide / 2 - stroke / 2;
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final circumference = 2 * math.pi * radius;
    final count = (circumference / 7).floor();
    final step = 2 * math.pi / count;
    final dash = step * 4 / 7;
    for (var i = 0; i < count; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * step,
        dash,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter old) => old.color != color;
}
