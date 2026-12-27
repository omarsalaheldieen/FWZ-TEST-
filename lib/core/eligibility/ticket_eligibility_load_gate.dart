import 'package:fwz/core/app/providers/user_tickets_provider.dart';

class TicketEligibilityLoadGate {
  const TicketEligibilityLoadGate._();

  /// True until both the catalog provider and [UserTicketsProvider] have
  /// settled for the current fetch (hasData alone stays true during reload).
  static bool isSettling({
    required bool catalogIsLoading,
    required bool catalogHasData,
    required bool catalogHasError,
    bool externalLoading = false,
    UserTicketsProvider? userTickets,
  }) {
    final ut = userTickets ?? UserTicketsProvider.instance;
    return externalLoading ||
        catalogIsLoading ||
        (!catalogHasData && !catalogHasError) ||
        !ut.hasData ||
        ut.isLoading;
  }
}
