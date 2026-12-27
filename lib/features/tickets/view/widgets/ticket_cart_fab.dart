import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Floating cart button with the item count (shown while the cart has
/// items); opens the cart.
class TicketCartFab extends StatelessWidget {
  final int count;
  final bool isDark;

  const TicketCartFab({super.key, required this.count, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final t = context.eventColors;
    final primary = t.actionPrimaryBg;
    final l10n = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: () => context.push(AppRoutes.cart),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: primary,
          borderRadius: context.eventRadii.full,
          boxShadow: [
            BoxShadow(
              color: context.eventColors.primaryGlow,
              blurRadius: 20,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(
              PhosphorIconsBold.shoppingCart,
              size: 20.r,
              color: t.textOnPrimary,
            ),
            SizedBox(width: 8.w),
            Text(
              l10n.ticketsViewCart(count),
              style: context.eventText.style(EventTextKind.labelLg).copyWith(color: t.textOnPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
