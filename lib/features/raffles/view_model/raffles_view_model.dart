import 'package:fwz/core/app/providers/raffles_provider.dart';
import 'package:fwz/core/app/providers/user_tickets_provider.dart';
import 'package:fwz/core/eligibility/settle_once_mixin.dart';
import 'package:fwz/core/eligibility/ticket_eligibility_load_gate.dart';
import 'package:fwz/data/models/raffle/raffle_model.dart';
import 'package:fwz/features/raffles/model/raffle_display.dart';
import 'package:material_ui/material_ui.dart';

/// Raffles page state: settle-log, the All and My lists, Scan-pill
/// visibility and reload.
class RafflesViewModel extends ChangeNotifier with SettleOnceMixin {
  final RafflesProvider _provider;

  RafflesViewModel({RafflesProvider? provider})
    : _provider = provider ?? RafflesProvider.instance {
    _provider.addListener(handleWatchedProviderChange);
    UserTicketsProvider.instance.addListener(handleWatchedProviderChange);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Both load()s skip a redundant fetch
      _provider.load();
      UserTicketsProvider.instance.load();
    });
  }

  @override
  void onSettled() => logRaffleEligibilitySummary('[RaffleEligibility]');

  @override
  void dispose() {
    _provider.removeListener(handleWatchedProviderChange);
    UserTicketsProvider.instance.removeListener(handleWatchedProviderChange);
    super.dispose();
  }

  // Provider passthrough; loading waits on both providers
  @override
  bool get isLoading => TicketEligibilityLoadGate.isSettling(
    catalogIsLoading: _provider.isLoading,
    catalogHasData: _provider.hasData,
    catalogHasError: _provider.hasError,
  );
  bool get hasError => _provider.hasError;
  String? get errorMessage => _provider.errorMessage;

  /// Reloads raffles and today's tickets together, so eligibility never
  /// uses stale ticket data.
  Future<void> reload() => Future.wait([
    _provider.refresh(),
    UserTicketsProvider.instance.reloadToday(),
  ]);

  // Lists
  /// Open raffles first, then the rest in server order (used by [mine]).
  List<RaffleModel> _ordered(List<RaffleModel> source) => [
    ...source.where((r) => r.isOpen),
    ...source.where((r) => !r.isOpen),
  ];

  /// All tab: [orderRafflesForAllTab] over the full catalog.
  List<RaffleModel> get all => orderRafflesForAllTab(_provider.raffles);

  /// My Raffles: entered raffles, open first, no day filter.
  List<RaffleModel> get mine => _ordered(_provider.myRaffles);

  /// Shows the Scan Raffle pill only when some raffle accepts QR entry.
  bool get anyQrRaffle => _provider.raffles.any((r) => r.allowQr);
}
