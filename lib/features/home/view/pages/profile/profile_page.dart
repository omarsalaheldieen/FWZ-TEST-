import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fwz/common/loading/fwz_refresh.dart';
import 'package:fwz/common/loading/fwz_spinner.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/app/providers/locale_provider.dart';
import 'package:fwz/core/app/providers/notification_provider.dart';
import 'package:fwz/core/app/providers/theme_provider.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/constants/event_palette.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/features/home/view/pages/profile/profile_view_model.dart';
import 'package:fwz/features/home/view/pages/profile/widgets/back_to_fwz_card.dart';
import 'package:fwz/features/home/view/pages/profile/widgets/profile_account_grid.dart';
import 'package:fwz/features/home/view/pages/profile/widgets/profile_ambient_glow.dart';
import 'package:fwz/features/home/view/pages/profile/widgets/profile_guest_view.dart';
import 'package:fwz/features/home/view/pages/profile/widgets/profile_header.dart';
import 'package:fwz/features/home/view/pages/profile/widgets/profile_section_label.dart';
import 'package:fwz/features/home/view/pages/profile/widgets/profile_settings_sections.dart';
import 'package:fwz/features/home/view/pages/profile/widgets/profile_sign_out_tile.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';

/// More tab: profile and settings when signed in, else the guest view.
/// The host shell refreshes it via [bindRefresh].
class ProfilePage extends StatefulWidget {
  /// Hands the host a refresh callback on mount, and null on dispose.
  final void Function(VoidCallback? refresh)? bindRefresh;

  /// "Back to FWZ" card; off on the events home, which is already FWZ.
  final bool showBackToFwz;

  /// Tickets card in the Account grid; off on the events home.
  final bool showTickets;

  const ProfilePage({
    super.key,
    this.bindRefresh,
    this.showBackToFwz = true,
    this.showTickets = true,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ProfileViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = ProfileViewModel(
      appState: context.read<AppStateProvider>(),
      userProvider: context.read<UserProvider>(),
      themeProvider: context.read<ThemeProvider>(),
      localeProvider: context.read<LocaleProvider>(),
    );
    widget.bindRefresh?.call(_vm.refresh);
  }

  @override
  void dispose() {
    widget.bindRefresh?.call(null);
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final signedIn = appState.isAuthenticated;
    return ChangeNotifierProvider.value(
      value: _vm,
      child: appState.isRestoringSession
          ? const Scaffold(body: Center(child: FwzSpinner()))
          : signedIn
          ? _ProfileView(
              showBackToFwz: widget.showBackToFwz,
              showTickets: widget.showTickets,
            )
          : ProfileGuestView(showBackToFwz: widget.showBackToFwz),
    );
  }
}

// Profile content with pull-to-refresh
class _ProfileView extends StatelessWidget {
  final bool showBackToFwz;
  final bool showTickets;

  const _ProfileView({required this.showBackToFwz, required this.showTickets});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileViewModel>();
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;
    final border = context.eventColorOr((p) => p.borderDefault, fwz: () => Theme.of(context).colorScheme.outline);
    final iconColor = context.eventColorOr((p) => p.textSecondary, fwz: () => context.appColors.inkMuted);
    final unread = context.watch<NotificationProvider>().unreadCount;
    final gap = SizedBox(height: 14.h);

    return Scaffold(
      backgroundColor: context.eventColorOr((p) => p.bgCanvas, fwz: () => Theme.of(context).scaffoldBackgroundColor),
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ProfileAmbientGlow(),
            FwzRefreshWrapper(
              onRefresh: () => vm.refresh(),
              child: SingleChildScrollView(
                // Clamping physics required by FwzRefreshWrapper.
                physics: const ClampingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 40.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ProfileHeader(vm: vm, isDark: isDark),
                    gap,
                    // Leaves the event (no back arrow there)
                    if (showBackToFwz) ...[
                      BackToFwzCard(onTap: () => context.go(AppRoutes.home)),
                      gap,
                    ],

                    ProfileSectionLabel(label: l10n.profileSectionAccount),
                    gap,
                    ProfileAccountGrid(
                      border: border,
                      items: [
                        ProfileAccountItem(
                          icon: PhosphorIconsBold.user,
                          label: l10n.profilePersonalInfo,
                          onTap: () => context.push(AppRoutes.personalInfo),
                        ),
                        ProfileAccountItem(
                          icon: PhosphorIconsBold.password,
                          label: l10n.profileChangePassword,
                          onTap: () => context.push(AppRoutes.changePassword),
                        ),
                        ProfileAccountItem(
                          icon: PhosphorIconsBold.envelopeSimple,
                          label: l10n.profileChangeEmailOrPhone,
                          onTap: () => context.push(AppRoutes.changeEmail),
                        ),
                        ProfileAccountItem(
                          icon: PhosphorIconsBold.bell,
                          label: l10n.profileNotifications,
                          badgeCount: unread,
                          onTap: () => context.push(AppRoutes.notifications),
                        ),
                        if (showTickets)
                          ProfileAccountItem(
                            icon: PhosphorIconsBold.ticket,
                            label: l10n.profileTickets,
                            onTap: () => context.push(AppRoutes.ticketsHub),
                          ),
                        ProfileAccountItem(
                          icon: PhosphorIconsBold.clockCounterClockwise,
                          label: l10n.profileOrders,
                          onTap: () => context.push(AppRoutes.myOrders),
                        ),
                      ],
                    ),
                    gap,

                    ProfileSettingsSections(
                      vm: vm,
                      iconColor: iconColor,
                      border: border,
                      signedIn: true,
                    ),
                    gap,

                    ProfileSignOutTile(
                      iconColor: iconColor,
                      border: context.eventColorOr((p) => p.statusDangerFg, fwz: () => context.appColors.danger),
                    ),

                    SizedBox(height: 40.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
