import 'package:fwz/core/app/providers/raffles_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/services/logger/log.dart';
import 'package:fwz/data/models/raffle/raffle_model.dart';
import 'package:fwz/features/raffles/model/raffle_eligibility.dart';
import 'package:fwz/l10n/app_localizations.dart';

// Countdown
/// Time left until [until], or null when there's none or it has passed. A
/// Duration, not a string: the widget formats the localized units.
Duration? raffleTimeRemaining(DateTime? until) {
  if (until == null) return null;
  final diff = until.toUtc().difference(DateTime.now().toUtc());
  return diff.isNegative ? null : diff;
}

/// [d] in its largest whole unit: "3d", "5h" or "12m".
String raffleDurationLabel(Duration d, AppLocalizations l10n) {
  if (d.inDays >= 1) return l10n.raffleTimeD(d.inDays);
  if (d.inHours >= 1) return l10n.raffleTimeH(d.inHours);
  return l10n.raffleTimeM(d.inMinutes);
}

// Eligibility settle-log
/// One log line per raffle; [tag] names the surface. Call only on a
/// loading-to-settled transition, never from build().
void logRaffleEligibilitySummary(String tag) {
  final raffles = RafflesProvider.instance.raffles;
  if (raffles.isEmpty) return;
  final userTickets = UserTicketsProvider.instance;
  // Title/id labels, like the "requires" segment
  final owned = userTickets.usedTicketTypeLabelsToday;

  for (final r in raffles) {
    final locked = r.isLockedFor(userTickets);
    // type/isOpen/myState explain cards that aren't locked yet still not
    // actionable
    log.info(
      '$tag "${r.title}" requires '
      '${r.ticketTypes.map((t) => '${t.title}/${t.id}').toList()}, '
      'user owns today $owned → locked=$locked '
      '(type=${r.type.name}, isOpen=${r.isOpen}, '
      'myState=${r.rawMyState.isEmpty ? '-' : r.rawMyState})',
    );
  }
}

// List ordering
/// Home teaser order: today's raffles minus ended ones, as can-apply-now,
/// then entered, then the rest.
List<RaffleModel> orderRafflesForDisplay(List<RaffleModel> source) {
  final today = source.where(_isToday).where((r) => !r.isEnded).toList();
  return [
    ...today.where((r) => r.canApplyNow),
    ...today.where((r) => !r.canApplyNow && r.hasEntered),
    ...today.where((r) => !r.canApplyNow && !r.hasEntered),
  ];
}

/// The apply window covers now or starts/ends today (local time); a raffle
/// with no window (ATTENDANCE) always counts.
bool _isToday(RaffleModel raffle) {
  final start = raffle.applyStartAt;
  final end = raffle.applyEndAt;
  if (start == null && end == null) return true;

  final now = DateTime.now();
  bool sameCalendarDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  if (start != null && sameCalendarDay(start.toLocal(), now)) return true;
  if (end != null && sameCalendarDay(end.toLocal(), now)) return true;
  if (start != null && end != null) {
    final startLocal = start.toLocal();
    final endLocal = end.toLocal();
    return !now.isBefore(startLocal) && !now.isAfter(endLocal);
  }
  return false;
}

// All Raffles tab ordering
/// All Raffles tab: today's never-entered raffles, shown Active, Locked,
/// Inactive, Ended.
List<RaffleModel> orderRafflesForAllTab(List<RaffleModel> source) {
  final userTickets = UserTicketsProvider.instance;
  final candidates = source.where(_isToday).where((r) => !r.hasEntered);

  final active = <RaffleModel>[];
  final locked = <RaffleModel>[];
  final inactive = <RaffleModel>[];
  final ended = <RaffleModel>[];

  for (final r in candidates) {
    if (!r.isActive) {
      inactive.add(r);
    } else if (r.isEnded) {
      ended.add(r);
    } else if (r.isLockedFor(userTickets)) {
      locked.add(r);
    } else {
      active.add(r);
    }
  }

  return [...active, ...locked, ...inactive, ...ended];
}
