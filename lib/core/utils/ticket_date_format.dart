import 'package:intl/intl.dart';

/// English month abbreviations, January first.
const kMonthAbbreviations = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// "YYYY-MM-DD" -> "Mon D, YYYY" e.g. "2026-07-14" -> "Jul 14, 2026".
/// Null/empty input returns ''; unparseable input returns [date] unchanged.
String formatEventDateShort(String? date) {
  if (date == null || date.isEmpty) return '';
  final dt = DateTime.tryParse(date);
  if (dt == null) return date;
  return formatDateShort(dt);
}

/// [date] as "Mon D, YYYY", e.g. "Jul 14, 2026".
String formatDateShort(DateTime date) =>
    '${kMonthAbbreviations[date.month - 1]} ${date.day}, ${date.year}';

/// [date] in [locale]'s short form, e.g. "Jul 14, 2026" / "١٤ يوليو ٢٠٢٦".
String formatLocalizedDate(DateTime date, String locale) =>
    DateFormat.yMMMd(locale).format(date);

/// 12-hour time with [locale]'s digits and day period, e.g. "2:05 PM".
String formatLocalizedTime(DateTime time, String locale) =>
    DateFormat('h:mm a', locale).format(time);

/// "Jul 14, 2026 · 2:05 PM" in [locale].
String formatLocalizedDateTime(DateTime date, String locale) =>
    '${formatLocalizedDate(date, locale)}'
    ' \u00b7 ${formatLocalizedTime(date, locale)}';

/// "HH:mm[:ss]" -> zero-padded 12-hour with a space before AM/PM,
/// e.g. "08:00" -> "08:00 AM". Null/empty input returns ''.
String formatEventTimeSpaced(String? time) {
  if (time == null || time.isEmpty) return '';
  try {
    final parts = time.split(':');
    int hour = int.parse(parts[0]);
    final minute = parts.length > 1 ? parts[1] : '00';
    final period = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12 == 0 ? 12 : hour % 12;
    return '${hour.toString().padLeft(2, '0')}:$minute $period';
  } catch (_) {
    return time;
  }
}

/// "HH:mm" -> compact 12-hour, no space, no zero-pad, e.g. "08:00" -> "8:00AM".
String formatEventTimeCompact(String raw) {
  try {
    final p = raw.split(':');
    if (p.length < 2) return raw;
    final h = int.tryParse(p[0]) ?? 0;
    final min = p[1];
    final period = h < 12 ? 'AM' : 'PM';
    final h12 = h == 0 ? 12 : (h > 12 ? h - 12 : h);
    return '$h12:$min$period';
  } catch (_) {
    return raw;
  }
}

/// "Jul 14, 2026 · 08:00 AM - 05:00 PM"; just the date without times,
/// "date · start" without an end, and '' without a date.
String formatEventCardDate(String? date, String? startTime, String? endTime) {
  if (date == null || date.isEmpty) return '';
  final short = formatEventDateShort(date);
  final start = formatEventTimeSpaced(startTime);
  final end = formatEventTimeSpaced(endTime);
  if (start.isEmpty && end.isEmpty) return short;
  if (end.isEmpty) return '$short \u00b7 $start';
  return '$short \u00b7 $start - $end';
}
