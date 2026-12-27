import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Container(
      color: Theme.of(context).bottomNavigationBarTheme.backgroundColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            height: 1,
            color: context.eventColorOr((p) => p.borderDefault, fwz: () => Theme.of(context).colorScheme.outline),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: 16.h,
              bottom:
                  MediaQuery.of(context).padding.bottom +
                  16.h, // extend into the system area
            ),
            child: Column(
              children: [
                Text(
                  l.copyRight,
                  style: context.eventText.or(EventTextKind.labelLg, fwz: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  )),
                ),
                SizedBox(height: 8.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _FooterLink(
                      text: l.help,
                      onTap: () {
                        context.push(AppRoutes.helpCenter);
                      },
                    ),
                    SizedBox(width: 27.w),
                    _FooterLink(
                      text: l.privacy,
                      onTap: () {
                        context.push(AppRoutes.privacyPolicy);
                      },
                    ),
                    SizedBox(width: 27.w),
                    _FooterLink(
                      text: l.terms,
                      onTap: () {
                        context.push(AppRoutes.terms);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;

  const _FooterLink({required this.text, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        text,
        style: context.eventText.or(EventTextKind.labelLg, fwz: Theme.of(context).textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w900,
          color: context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => Theme.of(context).colorScheme.primary),
        ))?.copyWith(color: context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => Theme.of(context).colorScheme.primary)),
      ),
    );
  }
}
