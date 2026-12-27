/// Reason codes for POST /participations/:id/report.
class ParticipationReportReason {
  ParticipationReportReason._();

  static const noShow = 'NO_SHOW';
  static const ruleViolation = 'RULE_VIOLATION';
  static const technicalIssue = 'TECHNICAL_ISSUE';
  static const disruptiveBehavior = 'DISRUPTIVE_BEHAVIOR';
  static const other = 'OTHER';

  /// All reasons, in display order.
  static const all = [
    noShow,
    ruleViolation,
    technicalIssue,
    disruptiveBehavior,
    other,
  ];
}
