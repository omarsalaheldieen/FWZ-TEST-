/// Day option in the ticket filter.
class TicketFilterDay {
  final String id;
  final String label;
  const TicketFilterDay({required this.id, required this.label});
}

/// Price bucket in the ticket filter (a null bound is open).
class TicketPriceRange {
  final String id;
  final String label;
  final double? min;
  final double? max;

  const TicketPriceRange({
    required this.id,
    required this.label,
    this.min,
    this.max,
  });

  bool matches(double price) {
    if (min != null && price < min!) return false;
    if (max != null && price > max!) return false;
    return true;
  }
}

const List<TicketPriceRange> kDefaultPriceRanges = [
  TicketPriceRange(id: 'free', label: 'Free', min: 0, max: 0),
  TicketPriceRange(id: 'lt100', label: 'Under 100', min: 1, max: 99),
  TicketPriceRange(id: '100_500', label: '100 – 500', min: 100, max: 500),
  TicketPriceRange(id: '500_1k', label: '500 – 1k', min: 501, max: 1000),
  TicketPriceRange(id: 'gt1k', label: '1k+', min: 1001, max: null),
];

const List<TicketFilterDay> kDefaultDayOptions = [
  TicketFilterDay(id: 'today', label: 'Today'),
  TicketFilterDay(id: 'tomorrow', label: 'Tomorrow'),
  TicketFilterDay(id: 'this_weekend', label: 'This Weekend'),
  TicketFilterDay(id: 'custom', label: 'Custom date'),
];

/// Range picked in the ticket date picker.
class TicketDateRange {
  final DateTime from;
  final DateTime to;
  const TicketDateRange({required this.from, required this.to});
}
