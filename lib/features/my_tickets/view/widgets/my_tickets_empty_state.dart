import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/features/my_tickets/view_model/my_tickets_view_model.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

class MyTicketsEmptyState extends StatelessWidget {
  final MyTicketsTab tab;

  /// Empty because of a search: shows "no matches" instead of "buy a ticket".
  final bool hasSearchQuery;

  const MyTicketsEmptyState({
    super.key,
    required this.tab,
    this.hasSearchQuery = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final isActive = tab == MyTicketsTab.active;

    final message = hasSearchQuery
        ? l10n.myTicketsEmptySearch
        : (isActive ? l10n.myTicketsEmptyActive : l10n.myTicketsEmptyHistory);
    final icon = hasSearchQuery
        ? PhosphorIconsFill.magnifyingGlass
        : (isActive
              ? PhosphorIconsFill.ticket
              : PhosphorIconsFill.clockCounterClockwise);

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 96.sp, color: context.eventColorOr((p) => p.actionPrimaryBg, fwz: () => c.accent)),
            SizedBox(height: 20.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.eventText.or(EventTextKind.titleMd, fwz: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
                fontSize: 18.sp,
                color: context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink),
              ))?.copyWith(color: context.eventColorOr((p) => p.textPrimary, fwz: () => c.ink)),
            ),
          ],
        ),
      ),
    );
  }
}
