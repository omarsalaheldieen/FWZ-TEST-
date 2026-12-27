class AppRoutes {
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const signup = '/signup';
  static const selectVerification = '/select-verification';
  static const verificationCode = '/verification-code';

  /// Public events home (landing page for guests and attendees).
  static const home = '/home';

  /// Event page sub-route of [home]; see [event].
  static const eventSubPath = 'events/:idOrSlug';
  static const eventParam = 'idOrSlug';
  static const eventPrefix = '$home/events/';

  /// Event page for an event id or slug.
  static String event(String idOrSlug) =>
      '$eventPrefix${Uri.encodeComponent(idOrSlug)}';

  /// Splash shown briefly after a language switch.
  static const languageSplash = '/language-splash';

  static const createPassword = '/create-password';

  static const privacyPolicy = '/privacy-policy';
  static const terms = '/terms';
  static const helpCenter = '/help-center';

  static const contactUs = '/contact-us';

  static const requestResetPassword = '/reset-password';
  static const verifyResetPasswordOtp = '/reset-password/verify-otp';
  static const createNewPassword = '/reset-password/new-password';

  // Change password
  static const changePassword = '/change-password';

  // Personal info
  static const personalInfo = '/personal-info';
  static const editPersonalField = '/personal-info/edit-field';
  static const editPersonalGender = '/personal-info/edit-gender';
  static const editPersonalBirthday = '/personal-info/edit-birthday';
  static const editPersonalCountryCity = '/personal-info/edit-country-city';

  // Devices
  static const devices = '/devices';

  // Change email / phone
  static const changeEmail = '/change-email';
  static const changeEmailConfirm = '/change-email/confirm';
  static const changePhone = '/change-phone';
  static const changePhoneConfirm = '/change-phone/confirm';

  // Re-auth
  static const reauth = '/reauth';

  // Tickets
  static const tickets = '/tickets';

  // Activations
  static const activations = '/activations';
  static const activationDetail =
      '/activations/detail'; // extra: String activationId

  // Raffles (the detail is a bottom sheet, not a route)
  static const raffles = '/raffles';

  /// Attendee raffle QR scanner (no permission gate).
  static const raffleScan = '/raffles/scan';

  // Quests (the detail is a bottom sheet, not a route)
  static const quests = '/quests';

  /// Attendee quest QR scanner; push with `extra: questId`.
  static const questScan = '/quests/scan';

  // Venue map
  static const venueMap = '/venue-map';

  // Tickets hub
  static const ticketsHub = '/tickets-hub';

  // My tickets
  static const myTickets = '/my-tickets';

  // My orders
  static const myOrders = '/orders';
  static const orderDetail = '/orders/detail';

  // Cart
  static const cart = '/cart';

  // Payment
  static const paymentCheckout = '/payment/checkout'; // loading page before SDK
  static const paymentWebview =
      '/payment/webview'; // DEPRECATED — redirects home
  static const paymentResult = '/payment/result'; // internal (needs extra)
  static const paymentSuccess =
      '/payment/success'; // deep link: fwz://payment/success
  static const paymentFail = '/payment/fail'; // deep link: fwz://payment/fail

  // Notifications
  static const notifications = '/notifications';

  // Leaderboard
  static const leaderboard = '/leaderboard';

  // Prizes (the grid is a Home tab; only the request screen is a route)
  static const prizesRequest = '/prizes/request';

  // Staff (permission-gated)
  static const ticketScan = '/staff/ticket-scan';
  static const featureScan = '/staff/feature-scan';
  static const activationOperate = '/staff/activation-operate';
  static const redemptionReview = '/staff/redemption-review';

  /// Staff raffle draw desk (its scan step is pushed from inside it).
  static const raffleDraw = '/staff/raffle-draw';

  /// Staff score desk: scan a QR, then add or subtract points.
  static const scoreAdmin = '/staff/score-admin';

  // Staff landing page (staff accounts land here instead of /home)
  static const staffHome = '/staff/home';

  /// Staff event picker; every other staff route needs a selected event.
  static const staffSelectEvent = '/staff/select-event';

  // Force update (any auth state; checked first in the redirect)
  static const forceUpdate = '/force-update';
}
