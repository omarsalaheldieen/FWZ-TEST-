import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fwz/common/layout/avatar_image.dart';
import 'package:fwz/common/layout/top_bar_icon_button.dart';
import 'package:fwz/common/layout/user_bar_skeleton.dart';
import 'package:fwz/core/app/providers/cart_provider.dart';
import 'package:fwz/core/app/providers/notification_provider.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/features/events_home/view/widgets/fwz_v2_primitives.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// Events home top bar (FWZ theme): a skeleton while the session is
/// checked, Login for guests, the user, Notifications and Cart otherwise.
class EventsHomeHeader extends StatelessWidget {
  final bool signedIn;
  final bool restoring;
  final VoidCallback onLogin;

  const EventsHomeHeader({
    super.key,
    required this.signedIn,
    required this.onLogin,
    this.restoring = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64.h,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: restoring
            ? const Row(children: [Expanded(child: UserBarSkeleton())])
            : signedIn
            ? const _SignedInBar()
            : _GuestBar(onLogin: onLogin),
      ),
    );
  }
}

class _GuestBar extends StatelessWidget {
  final VoidCallback onLogin;

  const _GuestBar({required this.onLogin});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Semantics(
          label: 'FWZ',
          image: true,
          child: SvgPicture.asset(
            'assets/images/fwz_wordmark.svg',
            width: 64.w,
            height: 28.w,
          ),
        ),
        const Spacer(),
        fwzActionButton(
          context,
          label: l10n.eventsHomeLogin,
          icon: Icons.login,
          onPressed: onLogin,
          height: 40,
          fontSize: 14,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          shrinkWrap: true,
        ),
      ],
    );
  }
}

/// Loads the cart and unread counts once per signed-in visit (also right
/// after a guest logs in here, since this bar then mounts).
class _SignedInBar extends StatefulWidget {
  const _SignedInBar();

  @override
  State<_SignedInBar> createState() => _SignedInBarState();
}

class _SignedInBarState extends State<_SignedInBar> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CartProvider>().load();
      context.read<NotificationProvider>().refreshUnread();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final user = context.watch<UserProvider>().user;
    final name = user?.displayName ?? user?.username ?? '';
    final cartCount = context.watch<CartProvider>().cartCount;
    final unread = context.watch<NotificationProvider>().unreadCount;

    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            label: '${l10n.welcomeGreeting} $name',
            excludeSemantics: true,
            child: GestureDetector(
              onTap: () => context.push(AppRoutes.personalInfo),
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: [
                  Container(
                    width: 48.r,
                    height: 48.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.colorScheme.primary,
                        width: 2,
                      ),
                    ),
                    child: ClipOval(
                      child: AvatarImage(size: 48.r, iconSize: 24.r),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.welcomeGreeting,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.w400,
                            height: 1,
                          ),
                        ),
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: theme.colorScheme.onPrimary,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: 8.w),
        TopBarIconButton(
          icon: PhosphorIconsFill.bell,
          badgeCount: unread,
          onTap: () => context.push(AppRoutes.notifications),
        ),
        SizedBox(width: 8.w),
        TopBarIconButton(
          icon: PhosphorIconsFill.shoppingCartSimple,
          badgeCount: cartCount,
          onTap: () => context.push(AppRoutes.cart),
        ),
      ],
    );
  }
}
