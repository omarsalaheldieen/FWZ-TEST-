/// Backend permission strings, exactly as GET /me returns them.
class PermissionKeys {
  PermissionKeys._();

  // Entry / ticket scanning
  static const entryScanRead = 'entry-scan:read';
  static const entryScanCreate = 'entry-scan:create';

  // Ticket feature scanning (booth perks)
  static const featureScanRead = 'feature-scan:read';
  static const featureScanProcess = 'feature-scan:process';
  static const ticketFeatureRead = 'ticket-feature:read';

  // Activation queue operation
  static const participationOperate = 'participation:operate';

  // Prize redemption desk (its role string isn't confirmed yet)
  static const redemptionProcess = 'redemption:process';

  // Raffle draws (staff desk)
  static const raffleDrawRead = 'raffle-draw:read';
  static const raffleDrawProcess = 'raffle-draw:process';

  // Score admin: one permission covers both scan and adjust.
  static const scoreAdjust = 'score:adjust';
}

class RoleKeys {
  RoleKeys._();

  static const ticketScan = 'ticket-scan';

  /// Title Case, verbatim from GET /me.
  static const featureScan = 'Feature Scan';

  /// Title Case, verbatim from GET /me.
  static const activationAdmin = 'Activation Admin';

  /// Verbatim from GET /me: lowercase "scan" (not "Raffle Scan").
  static const raffleScan = 'Raffle scan';

  /// Title Case, verbatim from GET /me.
  static const scoreAdmin = 'Score Admin';
}
