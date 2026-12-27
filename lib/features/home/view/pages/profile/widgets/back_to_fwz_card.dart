import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/constants/fwz_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// "FWZ Platform" banner that leaves the event for the events home, in
/// the event's always-dark brand gradient. Shown inside events only.
class BackToFwzCard extends StatelessWidget {
  final VoidCallback onTap;

  const BackToFwzCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final p = context.eventMediaColors;
    final ink = p.textOnPrimary;

    return Semantics(
      button: true,
      label: l10n.moreBackToFwz,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 66.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          decoration: BoxDecoration(
            borderRadius: context.eventRadii.or(EventRadiusToken.lg, fwz: 16),
            gradient: LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: [p.statusDangerFg, p.statusWarningFg],
            ),
          ),
          child: Row(
            children: [
              // White disc with the pink FWZ wordmark.
              Container(
                width: 38.r,
                height: 38.r,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: StaticColors.white,
                  shape: BoxShape.circle,
                ),
                child: SvgPicture.asset(
                  'assets/images/fwz_wordmark.svg',
                  width: 22.r,
                  height: 10.r,
                  colorFilter: const ColorFilter.mode(
                    FwzColors.pink,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                // Headline face, like the frame's title.
                child: Text(
                  l10n.moreFwzPlatform.toUpperCase(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.eventText.or(EventTextKind.badgeWide, fwz: theme.textTheme.displaySmall?.copyWith(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w800,
                    fontStyle: FontStyle.normal,
                    height: 1,
                    color: ink,
                  ))?.copyWith(color: ink),
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                l10n.moreBackToFwz,
                style: context.eventText.or(EventTextKind.badgeWide, fwz: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ))?.copyWith(color: ink),
              ),
              SizedBox(width: 12.w),
              PhosphorIcon(
                rtl
                    ? PhosphorIconsRegular.arrowLeft
                    : PhosphorIconsRegular.arrowRight,
                size: 20.r,
                color: ink,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
