class ApiEndpoints {
  // Auth
  static const login = '/auth/login';
  static const logout = '/auth/logout';
  static const logoutAll = '/auth/logout/all';

  static const sessions = '/auth/sessions';

  // Register
  static const registerValidate = '/auth/register/validate';
  static const sendOtp = '/auth/register/send-otp';
  static const verifyOtp = '/auth/register/verify';
  static const completeRegister = '/auth/register/complete';

  // Password reset
  static const forgotPasswordRequest = '/auth/forgot-password/request';
  static const forgotPasswordVerify = '/auth/forgot-password/verify';
  static const forgotPasswordReset = '/auth/forgot-password/reset';

  // Reauth
  static const reauthPassword = '/auth/reauth/verify/password';

  // User
  static const me = '/me';
  static const changePassword = '/me/change-password';

  static const changeEmail = '/me/email/change';
  static const confirmEmail = '/me/email/change/confirm';

  static const changePhone = '/me/phone/change';
  static const confirmPhone = '/me/phone/change/confirm';

  // Events (public, no token needed)
  /// GET /events — every public event with its days and default venue.
  static const events = '/events';

  /// GET /events/:idOrSlug — one event with its days and default venue.
  static String eventByIdOrSlug(String idOrSlug) =>
      '/events/${Uri.encodeComponent(idOrSlug)}';

  /// GET /event-days/today — the server's "today" for the active event.
  static const eventDaysToday = '/event-days/today';

  // Tickets
  /// GET /tickets?eventId=X — all tickets of an event.
  static const tickets = '/tickets';

  /// GET /tickets/:id
  static String ticketById(String id) => '/tickets/$id';

  // Checkout & orders
  static const checkout = '/checkout';
  static const verifyPayment = '/orders/me/verify-payment';

  /// GET /orders/me  — paginated order list
  static const myOrders = '/orders/me';

  /// GET /orders/me/:id — single order detail
  static String orderById(String id) => '/orders/me/$id';

  /// POST /orders/me/:id/retry-payment — body { clientType: "MOBILE" }.
  static String retryPayment(String orderId) =>
      '/orders/me/$orderId/retry-payment';

  // Uploads
  static const uploads = '/uploads';

  // Notifications
  /// GET /me/notifications — paginated notification list
  static const notifications = '/me/notifications';

  /// GET /me/notifications/unread-count — returns { count: int }
  static const notificationsUnreadCount = '/me/notifications/unread-count';

  /// POST /me/notifications/read-all — marks all as read
  static const notificationsReadAll = '/me/notifications/read-all';

  /// GET /me/notifications/:id/read — marks single notification as read
  static String notificationReadById(String id) => '/me/notifications/$id/read';

  // Device tokens
  /// POST /me/device-tokens — register FCM device token
  static const deviceTokens = '/me/device-tokens';

  // User tickets
  /// GET /user-tickets/me — the user's owned tickets.
  static const userTicketsMe = '/user-tickets/me';

  /// GET /user-tickets/me/today — the user's ticket for the server's "today".
  static const userTicketMeToday = '/user-tickets/me/today';

  /// GET /user-tickets/me/:id — owned ticket detail (has no price field).
  static String userTicketMeById(String userTicketId) =>
      '/user-tickets/me/$userTicketId';

  /// POST /user-tickets/me/:id/features/:featureId/reveal — returns { code }.
  static String userTicketFeatureReveal(
    String userTicketId,
    String featureId,
  ) => '/user-tickets/me/$userTicketId/features/$featureId/reveal';

  /// POST /user-tickets/:id/transfer
  /// Body: { method: "USERNAME"|"QR", username?, recipientQrCode? }
  static String userTicketTransfer(String userTicketId) =>
      '/user-tickets/$userTicketId/transfer';

  /// POST /user-tickets/:id/transfer/recipient-preview — checks the
  /// recipient before the transfer (same body as [userTicketTransfer]).
  static String userTicketTransferRecipientPreview(String userTicketId) =>
      '/user-tickets/$userTicketId/transfer/recipient-preview';

  /// POST /user-tickets/:id/switch/quote — priced quote, commits nothing.
  /// Body: { targetTicketId }.
  static String userTicketSwitchQuote(String userTicketId) =>
      '/user-tickets/$userTicketId/switch/quote';

  /// POST /user-tickets/:id/switch — commits the switch (may return Paymob
  /// payment data). Body: { targetTicketId, clientType: "MOBILE" }.
  static String userTicketSwitch(String userTicketId) =>
      '/user-tickets/$userTicketId/switch';

  /// GET /user-tickets/:id/switch/options — the source ticket and the
  /// tickets it can switch to.
  static String userTicketSwitchOptions(String userTicketId) =>
      '/user-tickets/$userTicketId/switch/options';

  // Prizes
  /// GET /prizes — full catalog, active and inactive (callers filter).
  /// TODO(backend): scope by eventId once the API supports it.
  static const prizes = '/prizes';

  // Redemptions: a draft selection, then a confirmed reservation
  /// GET /redemptions/me/context?eventId= — redeem eligibility and balance.
  static const redemptionContext = '/redemptions/me/context';

  /// GET (?eventId=) / PUT /redemptions/me/selection: the draft basket.
  /// PUT replaces the whole set.
  static const redemptionSelection = '/redemptions/me/selection';

  /// POST (confirm), GET (?eventId=) and PUT (full-set edit) the reservation.
  static const redemptionReservation = '/redemptions/me/reservation';

  // Redemption review (staff desk)
  /// POST /redemptions/review — an attendee's pending reservation by QR.
  /// Body: { qrCode, eventId }.
  static const redemptionReview = '/redemptions/review';

  /// POST /redemptions/confirm — fulfills a reviewed reservation.
  /// Body: { reservationId }.
  static const redemptionConfirm = '/redemptions/confirm';

  // Raffles
  /// GET /raffles — catalog including inactive rows (callers filter).
  static const raffles = '/raffles';

  /// GET /raffles/:id — the list shape plus `announcement`.
  static String raffleById(String id) => '/raffles/$id';

  /// POST /raffles/:id/apply — returns the full updated raffle.
  static String raffleApply(String id) => '/raffles/$id/apply';

  /// POST /raffles/scan — apply by QR. Body: { qrCode }.
  static const raffleScan = '/raffles/scan';

  /// Unused. GET /raffles/:id/participants — applicants with outcomes.
  static String raffleParticipants(String raffleId) =>
      '/raffles/$raffleId/participants';

  // Activations
  /// GET /activations — catalog with inline booth and ticket types.
  static const activations = '/activations';

  /// GET /activations/:id — single activation detail.
  static String activationById(String id) => '/activations/$id';

  // Participations (activation queues)
  /// POST /participations — join a queue. Body: { activationId }.
  static const participations = '/participations';

  /// POST /participations/:id/leave — leave the queue.
  static String participationLeave(String id) => '/participations/$id/leave';

  /// GET /participations/me?eventId= — the user's participations in one
  /// event (`eventId` required).
  static const myParticipations = '/participations/me';

  // Scores / leaderboard
  /// GET /scores/me?eventId= — { points, rank } in that event.
  static const scoresMe = '/scores/me';

  /// GET /scores/leaderboard?eventId= — public {eventDayId, items, me};
  /// `me` only when signed in, me.rank may be null.
  static const scoresLeaderboard = '/scores/leaderboard';

  // Score admin (staff)
  /// GET /users — paginated user directory (Score Admin picker).
  static const users = '/users';

  /// POST /scores/scan — a user's score today for the staff event.
  /// Body: { eventId, qrCode?, username? }.
  static const scoresScan = '/scores/scan';

  /// POST /scores/adjust — body { userId, eventId, operation, amount }.
  static const scoresAdjust = '/scores/adjust';

  // Entry scan (staff)
  /// POST /entry-scans — ticket check-in.
  /// Body: { eventId, qrCode, checkpointLabel? }.
  static const entryScanCheckIn = '/entry-scans';

  // Ticket features (staff)
  /// GET /ticket-features?eventId=X&isActive=true — the feature catalog.
  static const ticketFeatures = '/ticket-features';

  // Feature scan (staff)
  /// POST /feature-scans — body { qrCode, featureId }; always
  /// 200, the outcome is in `isSuccessful`/`reasonCode`.
  static const featureScans = '/feature-scans';

  // Activation operate (staff)
  /// GET /activations/assigned — activations this staff account operates.
  static const assignedActivations = '/activations/assigned';

  /// GET /activations/:id/participations — waiting + playing roster.
  static String activationParticipations(String activationId) =>
      '/activations/$activationId/participations';

  /// POST /activations/:id/participations/next — calls the next player.
  static String activationParticipationsNext(String activationId) =>
      '/activations/$activationId/participations/next';

  /// POST /participations/:id/play — WAITING_AREA → PLAYING.
  static String participationPlay(String participationId) =>
      '/participations/$participationId/play';

  /// POST /participations/:id/result — body { result: WIN|LOSE|DRAW }.
  static String participationResult(String participationId) =>
      '/participations/$participationId/result';

  /// POST /participations/:id/cancel — cancels a waiting participant.
  static String participationCancel(String participationId) =>
      '/participations/$participationId/cancel';

  /// POST /participations/:id/report — body { reason, details }.
  static String participationReport(String participationId) =>
      '/participations/$participationId/report';

  /// POST /participations/:id/remove — removes a participant.
  static String participationRemove(String participationId) =>
      '/participations/$participationId/remove';

  // Raffle draws (staff)
  /// GET /raffle-draws/pool?raffleId=X[&q=] — users that can be drawn.
  static const raffleDrawPool = '/raffle-draws/pool';

  /// GET /raffle-draws/cards?eventId=X[&raffleId=Y] — paginated draw entries.
  static const raffleDrawCards = '/raffle-draws/cards';

  /// POST /raffle-draws?eventId= — random draw. Body: { raffleId, count };
  /// drawnCount may be lower than requestedCount.
  static const raffleDraws = '/raffle-draws';

  /// POST /raffle-draws/manual — draws one user. Body: { raffleId, userId }.
  static const raffleDrawManual = '/raffle-draws/manual';

  /// POST /raffle-draws/scan — verifies a winner. Body: { raffleId, qrCode }.
  static const raffleDrawScan = '/raffle-draws/scan';

  /// POST /raffle-draws/entries/:id/resolve — body { status, note? }.
  static String raffleDrawResolve(String entryId) =>
      '/raffle-draws/entries/$entryId/resolve';

  // Banners
  /// GET /banners — public global banners (events home hero);
  /// `?eventId=X` — the banners of one event (event page carousel).
  static const banners = '/banners';

  // Featured games
  /// GET /featured-games?eventId=X — the games of one event (home band).
  static const featuredGames = '/featured-games';

  // Quests
  /// GET /quests — quest catalog for the active event day.
  static const quests = '/quests';

  /// POST /quests/:id/scan — body { qrCode }; returns the updated quest.
  static String questScanById(String id) => '/quests/$id/scan';

  /// POST /quests/:id/claim — credits the quest's score; returns the quest.
  static String questClaim(String id) => '/quests/$id/claim';

  // Themes
  /// GET /themes/:id — an event's theme: colours, fonts, radius (no auth).
  static String themeById(String id) => '/themes/${Uri.encodeComponent(id)}';

  // Settings
  /// GET /settings — feature flags and settings (no auth needed).
  static const settings = '/settings';
}
