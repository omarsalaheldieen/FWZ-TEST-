import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/inputs/custom_button.dart';
import 'package:fwz/common/layout/avatar_image.dart';
import 'package:fwz/common/layout/top_bar_icon_button.dart';
import 'package:fwz/common/layout/user_bar_skeleton.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/app/providers/cart_provider.dart';
import 'package:fwz/core/app/providers/event_provider.dart';
import 'package:fwz/core/app/providers/notification_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/routing/auth_gate.dart';
import 'package:fwz/core/theme/event_text.dart';
import 'package:fwz/core/theme/event_theme.dart';
import 'package:fwz/features/home/model/home_model.dart';
import 'package:fwz/features/home/view/widgets/event_logo.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Event page top bar: avatar, rank, points, notifications and cart when
/// signed in; the event logo and Login / Register for guests.
class HomeTopBar extends StatelessWidget {
  final HomeModel model;

  const HomeTopBar({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final subText = context.eventColors.textSecondary;
    final appState = context.watch<AppStateProvider>();
    final signedIn = appState.isAuthenticated;
    // Watch CartProvider so the badge updates in real time.
    final cartCount = context.watch<CartProvider>().cartCount;
    final unreadCount = context.watch<NotificationProvider>().unreadCount;
    final p = context.eventColors;

    // Stored session still being checked: same padding as the signed-in bar.
    if (appState.isRestoringSession) {
      return Padding(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 10.h),
        child: const Row(children: [Expanded(child: UserBarSkeleton())]),
      );
    }

    if (!signedIn) {
      return Padding(
        padding: EdgeInsets.fromLTRB(18.w, 8.h, 18.w, 8.h),
        child: Row(
          children: [
            EventLogo(event: context.watch<EventProvider>().event),
            const Spacer(),
            CustomButton(
              text: l10n.homeLoginRegister.toUpperCase(),
              height: 40,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              shrinkWrap: true,
              onPressed: () => AuthGate.openLogin(context),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 10.h),
      child: Row(
        children: [
          // Avatar and greeting
          Expanded(
            child: GestureDetector(
              onTap: () => context.push(AppRoutes.personalInfo),
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 48.r,
                        height: 48.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: p.actionPrimaryBg, width: 2),
                        ),
                        child: AvatarImage(size: 58.r, iconSize: 28.r),
                      ),

                      Positioned(
                        bottom: -8.h,
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 6.w),
                          decoration: BoxDecoration(
                            color: p.actionPrimaryBg,
                            borderRadius: context.eventRadii.full,
                          ),
                          child: Text(
                            '#${model.globalRank}',
                            style: context.eventText.style(EventTextKind.badge).copyWith(color: p.textOnPrimary),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(width: 10.w),

                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.welcomeGreeting,
                          style: context.eventText.style(EventTextKind.bodyLg).copyWith(color: subText),
                        ),
                        Text(
                          model.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.eventText.style(EventTextKind.labelLg).copyWith(color: context.eventColors.textPrimary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(width: 8.w),

          // Points badge
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: context.eventColors.actionPrimaryBg.withValues(alpha: 0.1),
              borderRadius: context.eventRadii.full,
              border: Border.all(
                color: context.eventColors.actionPrimaryBg.withValues(alpha: 0.5),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  model.points.toString(),
                  style: context.eventText.style(EventTextKind.labelLg).copyWith(color: context.eventColors.actionPrimaryBg),
                ),
                SizedBox(width: 4.w),
                Icon(
                  PhosphorIconsFill.lightning,
                  size: 16.r,
                  color: context.eventColors.actionPrimaryBg,
                ),
              ],
            ),
          ),

          SizedBox(width: 8.w),

          TopBarIconButton(
            icon: PhosphorIconsFill.bell,
            badgeCount: unreadCount,
            onTap: () => context.push(AppRoutes.notifications),
          ),
          SizedBox(width: 8.w),

          TopBarIconButton(
            icon: PhosphorIconsFill.shoppingCartSimple,
            badgeCount: cartCount,
            onTap: () => context.push(AppRoutes.cart),
          ),
        ],
      ),
    );
  }
}
