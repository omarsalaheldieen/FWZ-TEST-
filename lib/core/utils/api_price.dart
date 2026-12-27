/// An API money field as a string: numbers via toString, null as '0'.
/// [emptyAsZero] also turns '' into '0'.
String apiPriceString(dynamic value, {bool emptyAsZero = false}) {
  if (value is String) return emptyAsZero && value.isEmpty ? '0' : value;
  if (value is num) return value.toString();
  return '0';
}
