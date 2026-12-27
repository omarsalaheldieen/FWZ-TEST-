import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/app/providers/event_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/services/contact_service.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/home/view/widgets/event_logo.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Home footer: FWZ logo, social links (via ContactService) and copyright.
class HomeFooter extends StatelessWidget {
  const HomeFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 8.h),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Logo
            EventLogo(
              event: context.watch<EventProvider>().event,
              width: 96,
              height: 40,
              alignment: Alignment.center,
            ),

            SizedBox(height: 18.h),

            // Social buttons
            // Pinned LTR so the brand order doesn't flip in Arabic.
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _SocialButton(
                    icon: PhosphorIconsBold.facebookLogo,
                    url: ContactService.facebookUrl,
                  ),
                  SizedBox(width: 12.w),
                  const _SocialButton(
                    icon: PhosphorIconsBold.instagramLogo,
                    url: ContactService.instagramUrl,
                  ),
                  SizedBox(width: 12.w),
                  const _SocialButton(
                    icon: PhosphorIconsBold.tiktokLogo,
                    url: ContactService.tiktokUrl,
                  ),
                  SizedBox(width: 12.w),
                  const _SocialButton(
                    icon: PhosphorIconsBold.discordLogo,
                    url: ContactService.discordUrl,
                  ),
                ],
              ),
            ),

            SizedBox(height: 18.h),

            // Note + copyright
            Text(
              l10n.homeFooterCopyright,
              textAlign: TextAlign.center,
              style: context.eventText.style(EventTextKind.bodySm).copyWith(color: context.eventColors.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final IconData icon;
  final String url;

  const _SocialButton({required this.icon, required this.url});

  @override
  Widget build(BuildContext context) {
    final p = context.eventColors;
    return GestureDetector(
      onTap: () => ContactService().openUrl(url),
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 42.r,
        height: 42.r,
        decoration: BoxDecoration(
          color: p.bgSurface,
          border: Border.all(color: p.borderStrong),
          borderRadius: context.eventRadii.md,
        ),
        child: Center(
          child: PhosphorIcon(icon, size: 18.r, color: p.textPrimary),
        ),
      ),
    );
  }
}
