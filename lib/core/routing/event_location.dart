import 'package:fwz/core/app/providers/event_provider.dart';
import 'package:fwz/core/routing/app_routes.dart';

/// Event page of the event the user is in, or the events home when none.
String currentEventLocation() {
  final key = EventProvider.instance.currentKey;
  return key != null ? AppRoutes.event(key) : AppRoutes.home;
}
