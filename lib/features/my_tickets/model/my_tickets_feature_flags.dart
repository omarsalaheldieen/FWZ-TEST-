/// My Tickets feature flags: compile-time switches that hide a feature
/// without deleting its code.
class MyTicketsFeatureFlags {
  MyTicketsFeatureFlags._();

  /// "Gift This Ticket" row in MyTicketDetailSheet. Off hides the action only;
  /// past gifts keep their Gift and "Sent as a Gift" badges.
  static const bool giftFeatureEnabled = false;
}
