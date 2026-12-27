/// [value] without decimals when whole, else with [decimals] places:
/// 150.0 → "150", 7.5 → "7.50".
String formatAmount(num value, {int decimals = 2}) =>
    value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(decimals);
