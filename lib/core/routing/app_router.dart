import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:fwz/core/app/providers/app_state_provider.dart';
import 'package:fwz/core/app/providers/staff_event_provider.dart';
import 'package:fwz/core/app/providers/version_provider.dart';
import 'package:fwz/core/constants/permission_keys.dart';
import 'package:fwz/core/network/dio_client.dart';
import 'package:fwz/core/routing/app_routes.dart';
import 'package:fwz/core/routing/event_location.dart';
import 'package:fwz/core/routing/post_auth_navigator.dart';
import 'package:fwz/core/services/analytics/analytics_service.dart';
import 'package:fwz/core/services/code_push/code_push_service.dart';
import 'package:fwz/core/services/push/push_notification_service.dart';
import 'package:fwz/core/services/raffle_draw/raffle_draw_announcement_service.dart';
import 'package:fwz/data/models/checkout/checkout_model.dart';
import 'package:fwz/data/models/user/user_model.dart';
import 'package:fwz/features/activation_operate/view/activation_operate_page.dart';
import 'package:fwz/features/activations/view/activations_page.dart';
import 'package:fwz/features/auth/create_password/view/create_password_page.dart';
import 'package:fwz/features/auth/login/view/login_page.dart';
import 'package:fwz/features/auth/otp_code/view/otp_code_page.dart';
import 'package:fwz/features/auth/reset_password/create_new_password/view/create_new_password_view.dart';
import 'package:fwz/features/auth/reset_password/request_reset/view/reset_password_page.dart';
import 'package:fwz/features/auth/reset_password/verify_reset_otp/view_model/reset_password_otp_view_model.dart';
import 'package:fwz/features/auth/signup/view/signup_page.dart';
import 'package:fwz/features/auth/verification/select_verification/view/select_verification_page.dart';
import 'package:fwz/features/auth/verification/verification_code/view_model/verification_code_view_model.dart';
import 'package:fwz/features/cart/view/cart_page.dart';
import 'package:fwz/features/events_home/view/events_home_page.dart';
import 'package:fwz/features/feature_scan/view/feature_scan_page.dart';
import 'package:fwz/features/force_update/view/force_update_page.dart';
import 'package:fwz/features/home/view/home_page.dart';
import 'package:fwz/features/home/view/pages/map_page.dart';
import 'package:fwz/features/language_switch_splash/view/language_switch_splash_page.dart';
import 'package:fwz/features/leaderboard/view/leaderboard_page.dart';
import 'package:fwz/features/my_orders/view/my_orders_page.dart';
import 'package:fwz/features/my_orders/view/order_detail_page.dart';
import 'package:fwz/features/my_tickets/model/my_tickets_args.dart';
import 'package:fwz/features/my_tickets/view/my_tickets_page.dart';
import 'package:fwz/features/no_internet/view_model/connectivity_view_model.dart';
import 'package:fwz/features/notifications/view/notifications_page.dart';
import 'package:fwz/features/onboarding/view/onboarding_page.dart';
import 'package:fwz/features/payment/view/payment_checkout_page.dart';
import 'package:fwz/features/payment/view/payment_result_page.dart';
import 'package:fwz/features/prizes/view/prizes_request_page.dart';
import 'package:fwz/features/quests/view/quest_scan_page.dart';
import 'package:fwz/features/quests/view/quests_page.dart';
import 'package:fwz/features/raffle_draw/view/raffle_draw_page.dart';
import 'package:fwz/features/raffles/view/raffle_scan_page.dart';
import 'package:fwz/features/raffles/view/raffles_page.dart';
import 'package:fwz/features/redemption_review/view/redemption_review_page.dart';
import 'package:fwz/features/score_admin/view/score_admin_users_page.dart';
import 'package:fwz/features/settings/change_contact/model/change_contact_model.dart';
import 'package:fwz/features/settings/change_contact/view/change_contact_page.dart';
import 'package:fwz/features/settings/change_contact/view/confirm_contact_page.dart';
import 'package:fwz/features/settings/change_contact/view_model/change_contact_view_model.dart';
import 'package:fwz/features/settings/change_password/view/change_password_page.dart';
import 'package:fwz/features/settings/contact_us/view/contact_us_page.dart';
import 'package:fwz/features/settings/devices/view/devices_page.dart';
import 'package:fwz/features/settings/help_center/view/help_center_page.dart';
import 'package:fwz/features/settings/personal_info/view/edit_birthday_page.dart';
import 'package:fwz/features/settings/personal_info/view/edit_country_city_page.dart';
import 'package:fwz/features/settings/personal_info/view/edit_field_page.dart';
import 'package:fwz/features/settings/personal_info/view/edit_gender_page.dart';
import 'package:fwz/features/settings/personal_info/view/personal_info_page.dart';
import 'package:fwz/features/settings/privacy_policy/view/privacy_policy_page.dart';
import 'package:fwz/features/settings/reauth/view/reauth_page.dart';
import 'package:fwz/features/settings/terms_of_service/view/terms_page.dart';
import 'package:fwz/features/staff_home/view/staff_home_page.dart';
import 'package:fwz/features/staff_select_event/view/staff_select_event_page.dart';
import 'package:fwz/features/ticket_scan/view/ticket_scan_page.dart';
import 'package:fwz/features/tickets/view/tickets_page.dart';
import 'package:fwz/features/tickets_hub/view/tickets_hub_page.dart';
import 'package:go_router/go_router.dart';

/// Logs screen_view on push/pop from RouteSettings.name
/// (FirebaseAnalyticsObserver doesn't fire for GoRouter pages).
class _AnalyticsObserver extends NavigatorObserver {
  String? _currentRoute;

  void _log(String? name) {
    if (name == null || name.isEmpty) return;
    if (name == _currentRoute) return; // no duplicate logs
    _currentRoute = name;
    AnalyticsService.logScreenView(name);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _log(route.settings.name);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    // Log the screen we're returning to
    _log(previousRoute?.settings.name);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _log(newRoute?.settings.name);
  }
}

/// Push transition: CupertinoPage on iOS (swipe-back), an opaque slide on
/// Android (no white flicker).
Page<T> _buildPage<T>({
  required Widget child,
  required GoRouterState state,
  bool fullscreenDialog = false,
}) {
  if (Platform.isIOS) {
    return CupertinoPage<T>(
      key: state.pageKey,
      name: state.matchedLocation, // read by _AnalyticsObserver
      child: child,
      fullscreenDialog: fullscreenDialog,
    );
  }

  return CustomTransitionPage<T>(
    key: state.pageKey,
    name: state.matchedLocation, // read by _AnalyticsObserver
    child: child,
    fullscreenDialog: fullscreenDialog,
    opaque: true,
    barrierDismissible: false,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final slideIn =
          Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            ),
          );

      final slideOut =
          Tween<Offset>(
            begin: Offset.zero,
            end: const Offset(-0.3, 0.0),
          ).animate(
            CurvedAnimation(
              parent: secondaryAnimation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            ),
          );

      return SlideTransition(
        position: slideOut,
        child: SlideTransition(position: slideIn, child: child),
      );
    },
  );
}

/// Top-level status switch — no animation (redirect-driven).
NoTransitionPage<T> _buildTopLevelPage<T>({
  required Widget child,
  required GoRouterState state,
}) {
  return NoTransitionPage<T>(
    key: state.pageKey,
    name: state.matchedLocation, // read by _AnalyticsObserver
    child: child,
  );
}

// Permission-gated routes (UX only; the server does the real check).
const Map<String, String> permissionProtectedRoutes = {
  AppRoutes.ticketScan: PermissionKeys.entryScanCreate,
  AppRoutes.featureScan: PermissionKeys.featureScanProcess,
  AppRoutes.activationOperate: PermissionKeys.participationOperate,
  AppRoutes.redemptionReview: PermissionKeys.redemptionProcess,
  AppRoutes.raffleDraw: PermissionKeys.raffleDrawProcess,
  AppRoutes.scoreAdmin: PermissionKeys.scoreAdjust,
};

// Screens only signed-out users see; signed-in users are redirected away.
const Set<String> _authOnlyRoutes = {
  AppRoutes.onboarding,
  AppRoutes.login,
  AppRoutes.signup,
  AppRoutes.selectVerification,
  AppRoutes.verificationCode,
  AppRoutes.createPassword,
};

// Screens guests may open; every other screen asks them to log in first.
const Set<String> _guestRoutes = {
  ..._authOnlyRoutes,
  AppRoutes.home,
  AppRoutes.languageSplash,
  AppRoutes.forceUpdate,
  AppRoutes.requestResetPassword,
  AppRoutes.verifyResetPasswordOtp,
  AppRoutes.createNewPassword,
  AppRoutes.privacyPolicy,
  AppRoutes.terms,
  AppRoutes.helpCenter,
  AppRoutes.contactUs,
  AppRoutes.venueMap,
  // Public catalogs (actions inside still ask guests to log in)
  AppRoutes.tickets,
  AppRoutes.activations,
  AppRoutes.activationDetail,
  AppRoutes.quests,
  AppRoutes.raffles,
  AppRoutes.leaderboard,
  AppRoutes.paymentWebview,
  AppRoutes.paymentSuccess,
  AppRoutes.paymentFail,
};

bool _isGuestRoute(String location) =>
    _guestRoutes.contains(location) ||
    location.startsWith(AppRoutes.eventPrefix);

const _staffPrefix = '/staff/';

// The only routes staff accounts may reach.
Set<String> _staffAllowedRoutes() => {
  AppRoutes.staffHome,
  AppRoutes.staffSelectEvent,
  ...permissionProtectedRoutes.keys,
};

/// Staff landing route: Select Event until an event is chosen.
String _staffLanding() => StaffEventProvider.instance.hasEvent
    ? AppRoutes.staffHome
    : AppRoutes.staffSelectEvent;

GoRouter createRouter(
  AppStateProvider appState,
  ConnectivityViewModel connectivity,
  VersionProvider versionProvider,
) {
  final navigatorKey = GlobalKey<NavigatorState>();
  connectivity.navigatorKey = navigatorKey;

  DioClient.serverDown.navigatorKey = navigatorKey;
  DioClient.serverDown.dio = DioClient.dio;

  // Push notification taps navigate to /notifications via this key.
  PushNotificationService.navigatorKey = navigatorKey;

  // Raffle win takeover (.instance also wires its socket listener).
  RaffleDrawAnnouncementService.instance.navigatorKey = navigatorKey;

  // Code-push restart sheet.
  CodePushService.instance.navigatorKey = navigatorKey;

  final router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: _initialRoute(appState),
    // Re-run redirect on auth changes and when the version check resolves.
    refreshListenable: Listenable.merge([appState, versionProvider]),
    observers: [_AnalyticsObserver()],
    redirect: (context, state) {
      final location = state.matchedLocation;

      // Force update gate (any auth state, checked first)
      if (versionProvider.mustForceUpdate) {
        return location == AppRoutes.forceUpdate ? null : AppRoutes.forceUpdate;
      }
      if (location == AppRoutes.forceUpdate) {
        return AppRoutes.home; // home's own redirect resolves further
      }

      final status = appState.status;

      // No redirects until a stored session is confirmed or rejected.
      if (status == AppStatus.loading || status == AppStatus.restoring) {
        return null;
      }

      if (status == AppStatus.onboarding) {
        return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
      }

      if (status == AppStatus.unauthenticated) {
        if (location == AppRoutes.onboarding) return AppRoutes.home;
        if (_isGuestRoute(location)) return null;
        // Staff screens (e.g. right after a staff sign-out) are never a
        // post-login destination: an attendee logging in next would be sent
        // to a screen they can't open.
        if (location.startsWith(_staffPrefix)) return AppRoutes.home;
        // Protected screen: log in first, then land on it
        // (PostAuthNavigator rebuilds its back stack).
        appState.setPostAuthLocation(
          appState.postAuthLocation ?? state.uri.toString(),
        );
        return AppRoutes.login;
      }

      final user = appState.userProvider.user;
      final isStaff = user?.isStaff ?? false;

      // Auth screens reached with go() (e.g. after a password reset);
      // pushed ones are left by PostAuthNavigator.
      if (_authOnlyRoutes.contains(location)) {
        if (isStaff) return _staffLanding();
        return appState.postAuthLocation ?? AppRoutes.home;
      }

      // Staff only reach staffHome and their permitted screens, and every
      // one of those needs a selected event (Select Event is the exception).
      if (isStaff) {
        if (!_staffAllowedRoutes().contains(location)) {
          return _staffLanding();
        }
        if (location != AppRoutes.staffSelectEvent &&
            !StaffEventProvider.instance.hasEvent) {
          return AppRoutes.staffSelectEvent;
        }
      } else if (location == AppRoutes.staffHome ||
          location == AppRoutes.staffSelectEvent) {
        // Normal users never see the staff landing page.
        return AppRoutes.home;
      }

      final requiredPermission = permissionProtectedRoutes[location];
      if (requiredPermission != null) {
        final allowed = user?.permissions.contains(requiredPermission) ?? false;
        if (!allowed) return isStaff ? _staffLanding() : AppRoutes.home;
      }

      return null;
    },
    // Unknown route: fall back to home.
    onException: (context, state, router) {
      router.go(AppRoutes.home);
    },
    routes: [
      // Top-level status routes (no transition)
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (_, state) =>
            _buildTopLevelPage(child: const OnboardingPage(), state: state),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (_, state) =>
            _buildPage(child: const LoginPage(), state: state),
      ),
      GoRoute(
        path: AppRoutes.home,
        pageBuilder: (_, state) =>
            _buildTopLevelPage(child: const EventsHomePage(), state: state),
        routes: [
          // Event page: the event experience scoped to one event
          GoRoute(
            path: AppRoutes.eventSubPath,
            pageBuilder: (_, state) {
              final key = state.pathParameters[AppRoutes.eventParam] ?? '';
              return _buildPage(
                child: HomePage(key: ValueKey(key), eventKey: key),
                state: state,
              );
            },
          ),
        ],
      ),
      // Language-switch splash (must appear instantly)
      GoRoute(
        path: AppRoutes.languageSplash,
        pageBuilder: (_, state) => _buildTopLevelPage(
          child: LanguageSwitchSplashPage(
            returnTo: state.extra is String ? state.extra as String : null,
          ),
          state: state,
        ),
      ),
      GoRoute(
        path: AppRoutes.staffHome,
        pageBuilder: (_, state) =>
            _buildTopLevelPage(child: const StaffHomePage(), state: state),
      ),
      // Staff event picker: top-level after login, pushed to switch.
      GoRoute(
        path: AppRoutes.staffSelectEvent,
        pageBuilder: (_, state) =>
            _buildPage(child: const StaffSelectEventPage(), state: state),
      ),
      GoRoute(
        path: AppRoutes.forceUpdate,
        pageBuilder: (_, state) =>
            _buildTopLevelPage(child: const ForceUpdatePage(), state: state),
      ),

      // Auth flow
      GoRoute(
        path: AppRoutes.signup,
        pageBuilder: (_, state) =>
            _buildPage(child: const SignupPage(), state: state),
      ),
      GoRoute(
        path: AppRoutes.selectVerification,
        pageBuilder: (_, state) =>
            _buildPage(child: const VerificationPage(), state: state),
      ),
      GoRoute(
        path: AppRoutes.verificationCode,
        pageBuilder: (_, state) => _buildPage(
          child: const OtpCodePage(create: VerificationCodeViewModel.new),
          state: state,
        ),
      ),
      GoRoute(
        path: AppRoutes.createPassword,
        pageBuilder: (_, state) =>
            _buildPage(child: const CreatePasswordPage(), state: state),
      ),

      // Reset password
      GoRoute(
        path: AppRoutes.requestResetPassword,
        pageBuilder: (_, state) =>
            _buildPage(child: const ResetPasswordPage(), state: state),
      ),
      GoRoute(
        path: AppRoutes.verifyResetPasswordOtp,
        pageBuilder: (_, state) => _buildPage(
          child: const OtpCodePage(create: ResetPasswordOtpViewModel.new),
          state: state,
        ),
      ),
      GoRoute(
        path: AppRoutes.createNewPassword,
        pageBuilder: (_, state) =>
            _buildPage(child: const CreateNewPasswordPage(), state: state),
      ),

      // Settings
      GoRoute(
        path: AppRoutes.privacyPolicy,
        pageBuilder: (_, state) =>
            _buildPage(child: const PrivacyPolicyPage(), state: state),
      ),
      GoRoute(
        path: AppRoutes.terms,
        pageBuilder: (_, state) =>
            _buildPage(child: const TermsPage(), state: state),
      ),
      GoRoute(
        path: AppRoutes.helpCenter,
        pageBuilder: (_, state) =>
            _buildPage(child: const HelpCenterPage(), state: state),
      ),
      GoRoute(
        path: AppRoutes.contactUs,
        pageBuilder: (_, state) =>
            _buildPage(child: const ContactUsPage(), state: state),
      ),
      GoRoute(
        path: AppRoutes.changePassword,
        pageBuilder: (_, state) =>
            _buildPage(child: const ChangePasswordPage(), state: state),
      ),

      // Personal info
      GoRoute(
        path: AppRoutes.personalInfo,
        pageBuilder: (_, state) =>
            _buildPage(child: const PersonalInfoPage(), state: state),
      ),
      GoRoute(
        path: AppRoutes.editPersonalField,
        pageBuilder: (_, state) {
          final args = state.extra as EditFieldArgs;
          return _buildPage(
            child: EditFieldPage(args: args),
            state: state,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.editPersonalGender,
        pageBuilder: (_, state) {
          final args = state.extra as EditGenderArgs;
          return _buildPage(
            child: EditGenderPage(args: args),
            state: state,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.editPersonalBirthday,
        pageBuilder: (_, state) {
          final args = state.extra as EditBirthdayArgs;
          return _buildPage(
            child: EditBirthdayPage(args: args),
            state: state,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.editPersonalCountryCity,
        pageBuilder: (_, state) {
          final args = state.extra as EditCountryCityArgs;
          return _buildPage(
            child: EditCountryCityPage(args: args),
            state: state,
          );
        },
      ),

      // Devices
      GoRoute(
        path: AppRoutes.devices,
        pageBuilder: (_, state) =>
            _buildPage(child: const DevicesPage(), state: state),
      ),

      // Change email / phone
      GoRoute(
        path: AppRoutes.changeEmail,
        pageBuilder: (_, state) => _buildPage(
          child: const ChangeContactPage(initialTab: ContactType.email),
          state: state,
        ),
      ),
      GoRoute(
        path: AppRoutes.changePhone,
        pageBuilder: (_, state) => _buildPage(
          child: const ChangeContactPage(initialTab: ContactType.phone),
          state: state,
        ),
      ),
      GoRoute(
        path: AppRoutes.changeEmailConfirm,
        pageBuilder: (_, state) {
          final vm = state.extra as ChangeContactViewModel;
          return _buildPage(
            child: ConfirmContactPage(vm: vm),
            state: state,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.changePhoneConfirm,
        pageBuilder: (_, state) {
          final vm = state.extra as ChangeContactViewModel;
          return _buildPage(
            child: ConfirmContactPage(vm: vm),
            state: state,
          );
        },
      ),

      // Re-auth
      GoRoute(
        path: AppRoutes.reauth,
        pageBuilder: (_, state) =>
            _buildPage(child: const ReauthPage(), state: state),
      ),

      // Tickets
      GoRoute(
        path: AppRoutes.tickets,
        pageBuilder: (_, state) =>
            _buildPage(child: const TicketsPage(), state: state),
      ),

      // Activations
      GoRoute(
        path: AppRoutes.activations,
        pageBuilder: (_, state) =>
            _buildPage(child: const ActivationsPage(), state: state),
      ),

      // Deprecated: the detail is a bottom sheet; kept for stale deep links.
      GoRoute(
        path: AppRoutes.activationDetail,
        redirect: (_, _) => AppRoutes.activations,
      ),

      // Raffles (the detail is a bottom sheet)
      GoRoute(
        path: AppRoutes.raffles,
        pageBuilder: (_, state) =>
            _buildPage(child: const RafflesPage(), state: state),
      ),

      // Raffle QR scan (after /raffles so the literal path wins)
      GoRoute(
        path: AppRoutes.raffleScan,
        pageBuilder: (_, state) =>
            _buildPage(child: const RaffleScanPage(), state: state),
      ),

      // Quests (the detail is a bottom sheet)
      GoRoute(
        path: AppRoutes.quests,
        pageBuilder: (_, state) =>
            _buildPage(child: const QuestsPage(), state: state),
      ),

      // Venue map
      GoRoute(
        path: AppRoutes.venueMap,
        pageBuilder: (_, state) =>
            _buildPage(child: const MapPage(), state: state),
      ),

      // Quest QR scan (after /quests); extra: String questId (required)
      GoRoute(
        path: AppRoutes.questScan,
        pageBuilder: (_, state) {
          final questId = state.extra as String? ?? '';
          return _buildPage(
            child: QuestScanPage(questId: questId),
            state: state,
          );
        },
      ),

      // Tickets hub
      GoRoute(
        path: AppRoutes.ticketsHub,
        pageBuilder: (_, state) =>
            _buildPage(child: const TicketsHubPage(), state: state),
      ),

      // My tickets
      GoRoute(
        path: AppRoutes.myTickets,
        pageBuilder: (_, state) {
          // extra is optional (defaults to the active tab)
          final args = state.extra is MyTicketsArgs
              ? state.extra as MyTicketsArgs
              : null;
          return _buildPage(
            child: MyTicketsPage(args: args),
            state: state,
          );
        },
      ),

      // My orders
      GoRoute(
        path: AppRoutes.myOrders,
        pageBuilder: (_, state) =>
            _buildPage(child: const MyOrdersPage(), state: state),
      ),

      // Order detail
      GoRoute(
        path: AppRoutes.orderDetail,
        pageBuilder: (_, state) {
          final orderId = state.extra as String? ?? '';
          return _buildPage(
            child: OrderDetailPage(orderId: orderId),
            state: state,
          );
        },
      ),

      // Cart
      GoRoute(
        path: AppRoutes.cart,
        pageBuilder: (_, state) =>
            _buildPage(child: const CartPage(), state: state),
      ),

      // Payment checkout (loading page)
      GoRoute(
        path: AppRoutes.paymentCheckout,
        pageBuilder: (_, state) {
          final checkout = state.extra as CheckoutResponse;
          return _buildPage(
            child: PaymentCheckoutPage(checkoutResponse: checkout),
            state: state,
          );
        },
      ),

      // Deprecated: the WebView is a bottom sheet now; redirects home.
      GoRoute(
        path: AppRoutes.paymentWebview,
        redirect: (_, _) => currentEventLocation(),
      ),

      // Payment result (always calls verify-payment)
      GoRoute(
        path: AppRoutes.paymentResult,
        pageBuilder: (_, state) {
          final args = state.extra is PaymentResultArgs
              ? state.extra as PaymentResultArgs
              : const PaymentResultArgs();
          return _buildPage(
            child: PaymentResultPage(args: args),
            state: state,
          );
        },
      ),

      // Payment deep links: the SDK returns results directly.
      GoRoute(
        path: AppRoutes.paymentSuccess,
        redirect: (_, _) => currentEventLocation(),
      ),
      GoRoute(
        path: AppRoutes.paymentFail,
        redirect: (_, _) => currentEventLocation(),
      ),

      // Notifications
      GoRoute(
        path: AppRoutes.notifications,
        pageBuilder: (_, state) =>
            _buildPage(child: const NotificationsPage(), state: state),
      ),

      // Leaderboard
      GoRoute(
        path: AppRoutes.leaderboard,
        pageBuilder: (_, state) =>
            _buildPage(child: const LeaderboardPage(), state: state),
      ),

      // Prizes request (draft basket)
      GoRoute(
        path: AppRoutes.prizesRequest,
        pageBuilder: (_, state) =>
            _buildPage(child: const PrizesRequestPage(), state: state),
      ),

      // Staff: ticket scan
      GoRoute(
        path: AppRoutes.ticketScan,
        pageBuilder: (_, state) =>
            _buildPage(child: const TicketScanPage(), state: state),
      ),

      // Staff: feature scan
      GoRoute(
        path: AppRoutes.featureScan,
        pageBuilder: (_, state) =>
            _buildPage(child: const FeatureScanPage(), state: state),
      ),

      // Staff: activation operate
      GoRoute(
        path: AppRoutes.activationOperate,
        pageBuilder: (_, state) =>
            _buildPage(child: const ActivationOperatePage(), state: state),
      ),

      // Staff: redemption review
      GoRoute(
        path: AppRoutes.redemptionReview,
        pageBuilder: (_, state) =>
            _buildPage(child: const RedemptionReviewPage(), state: state),
      ),

      // Staff: raffle draw
      GoRoute(
        path: AppRoutes.raffleDraw,
        pageBuilder: (_, state) =>
            _buildPage(child: const RaffleDrawPage(), state: state),
      ),

      // Staff: score admin (user picker; the scanner is pushed from it)
      GoRoute(
        path: AppRoutes.scoreAdmin,
        pageBuilder: (_, state) =>
            _buildPage(child: const ScoreAdminUsersPage(), state: state),
      ),
    ],
  );

  // Sign-in completion navigates through the router instance.
  PostAuthNavigator.router = router;
  return router;
}

String _initialRoute(AppStateProvider appState) {
  switch (appState.status) {
    case AppStatus.onboarding:
      return AppRoutes.onboarding;
    case AppStatus.authenticated:
      final isStaff = appState.userProvider.user?.isStaff ?? false;
      return isStaff ? _staffLanding() : AppRoutes.home;
    case AppStatus.unauthenticated:
    case AppStatus.loading:
    case AppStatus.restoring:
      return AppRoutes.home;
  }
}
