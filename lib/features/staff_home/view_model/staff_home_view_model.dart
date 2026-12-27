import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/app/providers/staff_event_provider.dart';
import 'package:fwz/core/app/providers/theme_provider.dart';
import 'package:fwz/core/app/providers/user_provider.dart';
import 'package:fwz/core/constants/permission_keys.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/data/models/event/event_model.dart';
import 'package:fwz/data/models/user/user_model.dart';
import 'package:fwz/data/repositories/profile_repository.dart';
import 'package:fwz/features/staff_home/model/staff_action.dart';
import 'package:fwz/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Staff home: user data, the selected event, the permission-gated job
/// list, theme toggle and logout.
class StaffHomeViewModel extends ChangeNotifier {
  final AppStateProvider _appState;
  final UserProvider _userProvider;
  final ThemeProvider _themeProvider;
  final StaffEventProvider _staffEvent = StaffEventProvider.instance;

  StaffHomeViewModel({
    required AppStateProvider appState,
    required UserProvider userProvider,
    required ThemeProvider themeProvider,
  }) : _appState = appState,
       _userProvider = userProvider,
       _themeProvider = themeProvider {
    _staffEvent.addListener(notifyListeners);
    // Idempotent: no request once the event is known.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _staffEvent.resolve();
    });
  }

  UserModel? get user => _userProvider.user;

  /// False after the stored event was dropped (gone or ended).
  bool get hasEvent => _staffEvent.hasEvent;

  /// The selected event; null while it resolves.
  EventModel? get event => _staffEvent.event;

  /// Opens Select Event to switch (staff home stays underneath).
  void onSwitchEvent(BuildContext context) {
    AnalyticsService.logStaffActionSelected(action: 'staff_event_switch');
    context.push(AppRoutes.staffSelectEvent);
  }

  /// Second check behind the router redirect (the real gate).
  bool get isStaff => user?.isStaff ?? false;

  String get displayName {
    final u = user;
    if (u == null) return '';
    return u.displayName.isNotEmpty ? u.displayName : u.username;
  }

  String get username => user?.username ?? '';

  /// Raw backend role keys (e.g. ["ticket-scan"]); [roleLabels] for display.
  List<String> get roles => user?.roles ?? const [];

  /// Localized labels for the user's known roles (StaffTopBar); unknown roles
  /// are skipped.
  List<String> roleLabels(AppLocalizations l10n) {
    return roles
        .map((role) {
          switch (role) {
            case RoleKeys.ticketScan:
              return l10n.staffRoleTicketScan;
            case RoleKeys.featureScan:
              return l10n.staffRoleFeatureScan;
            case RoleKeys.activationAdmin:
              return l10n.staffRoleActivationAdmin;
            case RoleKeys.raffleScan:
              return l10n.staffRoleRaffleScan;
            case RoleKeys.scoreAdmin:
              return l10n.staffRoleScoreAdmin;
            default:
              return null;
          }
        })
        .whereType<String>()
        .toList();
  }

  /// One job per permission the user has. To add one: a permission key, a
  /// route (guarded if needed) and one `if (u.hasPermission(...))` block.
  List<StaffAction> jobs(AppLocalizations l10n) {
    final u = user;
    if (u == null) return const [];
    final actions = <StaffAction>[];

    if (u.hasPermission(PermissionKeys.entryScanCreate)) {
      actions.add(
        StaffAction(
          requiredPermission: PermissionKeys.entryScanCreate,
          title: l10n.qrFabScanTitle,
          subtitle: l10n.qrFabScanSubtitle,
          icon: PhosphorIconsBold.qrCode,
          route: AppRoutes.ticketScan,
        ),
      );
    }

    if (u.hasPermission(PermissionKeys.featureScanProcess)) {
      actions.add(
        StaffAction(
          requiredPermission: PermissionKeys.featureScanProcess,
          title: l10n.staffFeatureScanTitle,
          subtitle: l10n.staffFeatureScanSubtitle,
          icon: PhosphorIconsBold.scan,
          route: AppRoutes.featureScan,
        ),
      );
    }

    if (u.hasPermission(PermissionKeys.participationOperate)) {
      actions.add(
        StaffAction(
          requiredPermission: PermissionKeys.participationOperate,
          title: l10n.staffOperateTitle,
          subtitle: l10n.staffOperateSubtitle,
          icon: PhosphorIconsBold.gameController,
          route: AppRoutes.activationOperate,
        ),
      );
    }

    if (u.hasPermission(PermissionKeys.redemptionProcess)) {
      actions.add(
        StaffAction(
          requiredPermission: PermissionKeys.redemptionProcess,
          title: l10n.staffRedemptionReviewTitle,
          subtitle: l10n.staffRedemptionReviewSubtitle,
          icon: PhosphorIconsBold.gift,
          route: AppRoutes.redemptionReview,
        ),
      );
    }

    if (u.hasPermission(PermissionKeys.raffleDrawProcess)) {
      actions.add(
        StaffAction(
          requiredPermission: PermissionKeys.raffleDrawProcess,
          title: l10n.staffRaffleDrawTitle,
          subtitle: l10n.staffRaffleDrawSubtitle,
          icon: PhosphorIconsBold.trophy,
          route: AppRoutes.raffleDraw,
        ),
      );
    }

    if (u.hasPermission(PermissionKeys.scoreAdjust)) {
      actions.add(
        StaffAction(
          requiredPermission: PermissionKeys.scoreAdjust,
          title: l10n.staffScoreAdminTitle,
          subtitle: l10n.staffScoreAdminSubtitle,
          icon: PhosphorIconsBold.chartLineUp,
          route: AppRoutes.scoreAdmin,
        ),
      );
    }

    return actions;
  }

  /// Logs the analytics event, then pushes the job's route.
  void onJobTap(BuildContext context, StaffAction action) {
    AnalyticsService.logStaffActionSelected(action: action.requiredPermission);
    context.push(action.route);
  }

  // Theme (same toggle as MoreViewModel)
  bool get isDarkMode => _themeProvider.themeMode == ThemeMode.dark;

  Future<void> toggleTheme() => _themeProvider.toggleDarkLight();

  /// POST /auth/logout and clear the stored tokens, then sign out, so the
  /// next launch doesn't sign the staff account back in.
  Future<void> onLogout() async {
    await ProfileRepository.instance.logout();
    await _appState.signOut();
  }

  @override
  void dispose() {
    _staffEvent.removeListener(notifyListeners);
    super.dispose();
  }
}
