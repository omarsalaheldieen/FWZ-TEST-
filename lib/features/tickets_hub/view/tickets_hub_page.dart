import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/my_tickets/model/my_tickets_args.dart';
import 'package:fwz/features/my_tickets/view_model/my_tickets_view_model.dart';
import 'package:fwz/features/tickets_hub/view/widgets/tickets_hub_tile.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Tickets hub (from the profile page): Available Tickets and My Tickets
/// (active tab).
class TicketsHubPage extends StatelessWidget {
  const TicketsHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final border = context.eventColorOr(
      (p) => p.borderDefault,
      fwz: () => colors.border,
    );

    return Scaffold(
      backgroundColor: context.eventColorOr(
        (p) => p.bgCanvas,
        fwz: () => theme.scaffoldBackgroundColor,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 8.h),

            // Back button row
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: GestureDetector(
                onTap: () => context.pop(),
                child: Container(
                  width: 35.r,
                  height: 35.r,
                  decoration: BoxDecoration(
                    borderRadius: context.eventRadii.or(
                      EventRadiusToken.full,
                      fwz: 999,
                    ),
                    border: Border.all(color: border, width: 1.5),
                  ),
                  child: PhosphorIcon(
                    PhosphorIconsBold.arrowLeft,
                    size: 20.r,
                    color: context.eventColorOr(
                      (p) => p.textSecondary,
                      fwz: () => theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.h),

            // Section label "Tickets"
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                l10n.profileTickets,
                style: context.eventText
                    .or(
                      EventTextKind.bodyLgMedium,
                      fwz: theme.textTheme.titleSmall?.copyWith(
                        color: context.eventColorOr(
                          (p) => p.textSecondary,
                          fwz: () => colors.inkMuted,
                        ),
                        fontWeight: FontWeight.w600,
                        fontSize: 16.sp,
                        letterSpacing: 0.2,
                      ),
                    )
                    ?.copyWith(
                      color: context.eventColorOr(
                        (p) => p.textSecondary,
                        fwz: () => colors.inkMuted,
                      ),
                    ),
              ),
            ),
            SizedBox(height: 12.h),

            // Tiles
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                children: [
                  TicketsHubTile(
                    icon: PhosphorIconsBold.ticket,
                    label: l10n.availableTicketsTitle,
                    onTap: () => context.push(AppRoutes.tickets),
                  ),

                  // My Tickets → navigates to active tab
                  TicketsHubTile(
                    icon: PhosphorIconsBold.ticket,
                    label: l10n.ticketsHubMyTickets,
                    onTap: () => context.push(
                      AppRoutes.myTickets,
                      extra: const MyTicketsArgs(
                        initialTab: MyTicketsTab.active,
                      ),
                    ),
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
