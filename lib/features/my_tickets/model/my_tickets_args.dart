import 'package:fwz/features/my_tickets/model/my_tickets_tab.dart';

/// Route extra for /my-tickets that picks the initial tab.
class MyTicketsArgs {
  /// Tab selected on open; defaults to [MyTicketsTab.active].
  final MyTicketsTab initialTab;

  const MyTicketsArgs({this.initialTab = MyTicketsTab.active});
}
