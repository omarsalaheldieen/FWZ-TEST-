import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class BottomHelpSection extends StatelessWidget {
  final String needHelpText;
  final String contactSupportText;

  const BottomHelpSection({
    super.key,
    required this.needHelpText,
    required this.contactSupportText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).bottomNavigationBarTheme.backgroundColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            height: 1.5,
            color: context.eventColorOr((p) => p.borderDefault, fwz: () => Theme.of(context).colorScheme.outline),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: 16.h,
              bottom: MediaQuery.of(context).padding.bottom + 16.h,
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$needHelpText ',
                      style: context.eventText.or(EventTextKind.bodyMd, fwz: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: context.eventColorOr((p) => p.textSecondary, fwz: () => Theme.of(
                          context,
                        ).colorScheme.onSecondaryContainer),
                      ))?.copyWith(color: context.eventColorOr((p) => p.textSecondary, fwz: () => Theme.of(
                          context,
                        ).colorScheme.onSecondaryContainer)),
                    ),
                    GestureDetector(
                      onTap: () {
                        context.push(AppRoutes.helpCenter);
                      },
                      child: Text(
                        contactSupportText,
                        style: context.eventText.or(EventTextKind.bodyMd, fwz: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => Theme.of(context).colorScheme.primary),
                        ))?.copyWith(color: context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => Theme.of(context).colorScheme.primary)),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
