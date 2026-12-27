import 'package:fwz/l10n/app_localizations.dart';

/// "1.2k" past 1000, otherwise the bare number.
String formatLeaderboardPoints(int points) {
  if (points >= 1000) return '${(points / 1000).toStringAsFixed(1)}k';
  return '$points';
}

/// Compact "Updated {time} ago" chunk ("3m", "1h", "2d"); null under a
/// minute, so callers use the "just now" string.
String? formatLeaderboardTimeAgoChunk(DateTime updatedAt) {
  final diff = DateTime.now().difference(updatedAt);
  if (diff.inMinutes < 1) return null;
  if (diff.inMinutes < 60) return '${diff.inMinutes}m';
  if (diff.inHours < 24) return '${diff.inHours}h';
  return '${diff.inDays}d';
}

/// Localized "Updated Xm ago" label, shared by the page and the Home teaser;
/// null (hide the label) when nothing has loaded yet.
String? formatLeaderboardUpdatedLabel(
  AppLocalizations l10n,
  DateTime? updatedAt,
) {
  if (updatedAt == null) return null;
  final chunk = formatLeaderboardTimeAgoChunk(updatedAt);
  if (chunk == null) return l10n.homeLeaderboardUpdatedJustNow;
  return l10n.homeLeaderboardUpdatedAgo(chunk);
}
