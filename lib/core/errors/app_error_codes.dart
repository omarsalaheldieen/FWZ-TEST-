class AppErrorCode {
  static const resourceAlreadyExists = 'RESOURCE_ALREADY_EXISTS';
  static const authSignupExpired = 'AUTH_SIGNUP_EXPIRED';
  static const resourceNotFound = 'RESOURCE_NOT_FOUND';
  static const authOtpInvalid = 'AUTH_OTP_INVALID';
  static const authTokenInvalid = 'AUTH_TOKEN_INVALID';
  static const validationError = 'VALIDATION_ERROR';
  static const authInvalidCredentials = 'AUTH_INVALID_CREDENTIALS';
  static const authTransactionalTokenInvalid =
      'AUTH_TRANSACTIONAL_TOKEN_INVALID';
  static const authLoginLocked = 'AUTH_LOGIN_LOCKED';
  static const authAccountLocked = 'AUTH_ACCOUNT_LOCKED';
  static const badRequestPasswordUnchanged = 'BAD_REQUEST_PASSWORD_UNCHANGED';
  static const authSessionExpired = 'AUTH_SESSION_EXPIRED';
  static const unknown = 'UNKNOWN_ERROR';
  static const forbiddenReauthRequired = 'FORBIDDEN_REAUTH_REQUIRED';
  static const authInvalidPassword = 'AUTH_INVALID_PASSWORD';
  static const badRequestSameEmail = 'BAD_REQUEST_SAME_EMAIL';
  static const badRequestSamePhone = 'BAD_REQUEST_SAME_PHONE';
  static const rateOtpLimitExceeded = 'RATE_OTP_LIMIT_EXCEEDED';
  static const uploadSizeExceeded = 'UPLOAD_SIZE_EXCEEDED';

  /// Cart limit reached. POST /checkout also uses it, with `details.ticket`,
  /// for a ticket that is no longer purchasable.
  static const unprocessableContent = 'UNPROCESSABLE_CONTENT';

  /// Checkout: the requested quantity is no longer available
  /// (`details.ticket`, `requestedQuantity`, `availableQuantity`).
  static const ticketQuantityUnavailable = 'TICKET_QUANTITY_UNAVAILABLE';

  /// Set by ErrorInterceptor for 500/502/503. The server-down overlay
  /// handles it, so ViewModels ignore it.
  static const serverError = 'SERVER_ERROR';

  /// The server is overwhelmed and refuses new requests until `retryAfter`
  /// seconds pass; also raised locally for held calls.
  static const systemOverloaded = 'SYSTEM_OVERLOADED';

  /// NestJS ValidationPipe failure (distinct from [validationError]).
  static const validationFailed = 'VALIDATION_FAILED';

  /// Generic conflict (e.g. ticket already transferred); the text is
  /// feature-specific (AppErrorMapper.mapTicketTransfer).
  static const resourceConflict = 'RESOURCE_CONFLICT';

  /// No active event day to scan against. Other entry-scan outcomes are
  /// 200 responses with a reasonCode, not errors.
  static const eventNotActive = 'EVENT_NOT_ACTIVE';

  // Activation operate (staff)
  /// No QUEUED participant to call.
  static const participationQueueEmpty = 'PARTICIPATION_QUEUE_EMPTY';

  /// The activation's WAITING_AREA is already at capacity.
  /// `details`: { capacity: int, occupancy: int }.
  static const participationWaitingAreaFull = 'PARTICIPATION_WAITING_AREA_FULL';

  /// The PLAYING area is full (POST /participations/:id/play).
  /// `details`: { capacity: int, occupancy: int }.
  static const participationPlayingAreaFull = 'PARTICIPATION_PLAYING_AREA_FULL';

  /// The participation can no longer make this transition (stale entry).
  /// `details`: { participationId, to }.
  static const participationInvalidTransition =
      'PARTICIPATION_INVALID_TRANSITION';

  /// Max simultaneous active queues reached. `details`: { max, current }.
  static const participationMaxQueuesReached =
      'PARTICIPATION_MAX_QUEUES_REACHED';

  /// Joining an activation before checking in today.
  static const participationNotEnteredToday = 'PARTICIPATION_NOT_ENTERED_TODAY';

  // Prize redemption
  /// The selection or request is no longer valid; `details` explains why.
  static const prizeSelectionInvalid = 'PRIZE_SELECTION_INVALID';

  // Raffle draws (staff)
  /// The scanned user has no pending (drawn, unresolved) entry in this
  /// raffle. `details`: { raffleId, userId }.
  static const raffleNoOpenEntry = 'RAFFLE_NO_OPEN_ENTRY';

  /// The scanned user already won this raffle. `details`: { raffleId, userId }.
  static const raffleAlreadyWon = 'RAFFLE_ALREADY_WON';

  /// Draw rejected: the prize has no units left. `details`: { prizeId }.
  static const rafflePrizeExhausted = 'RAFFLE_PRIZE_EXHAUSTED';

  /// Draw rejected: nobody is left in the pool. `details`: { raffleId }.
  static const rafflePoolEmpty = 'RAFFLE_POOL_EMPTY';

  // Raffle application (attendee)
  /// The scanned QR isn't a raffle stand.
  static const raffleQrInvalid = 'RAFFLE_QR_INVALID';

  /// The raffle draws from everyone at the event; nothing to apply to.
  static const raffleNotApplicable = 'RAFFLE_NOT_APPLICABLE';

  /// Applying to a raffle before checking in today.
  static const raffleNotEnteredToday = 'RAFFLE_NOT_ENTERED_TODAY';

  // Quests
  /// The scanned quest is hidden (`isVisible: false`).
  static const questNotVisible = 'QUEST_NOT_VISIBLE';

  /// A well-formed QR that doesn't resolve to any quest.
  static const questQrInvalid = 'QUEST_QR_INVALID';

  /// The QR belongs to a different quest than the one being scanned.
  static const questQrMismatch = 'QUEST_QR_MISMATCH';

  /// Claim rejected: scoring is paused event-wide.
  static const scorePaused = 'SCORE_PAUSED';

  // Score admin (staff)
  /// Adjusting the score of a user who hasn't checked in today.
  static const scoreNotEnteredToday = 'SCORE_NOT_ENTERED_TODAY';
}
