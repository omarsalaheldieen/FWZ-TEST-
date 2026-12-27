import 'package:fwz/core/theme/app_theme_colors.dart';
import 'package:fwz/core/utils/app_l10n.dart';
import 'package:fwz/data/models/notification/notification_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// View-ready notification card: tone colour, icon, timestamp, target ids
/// and an Arabic-content flag (content-based, for RTL and Cairo).
class NotificationCardModel {
  const NotificationCardModel({
    required this.id,
    required this.title,
    required this.body,
    required this.formattedTimestamp,
    required this.isRead,
    required this.isToday,
    required this.isArabicContent,
    required this.tone,
    required this.iconData,
    this.orderId,
    this.hasTicketTarget = false,
    this.activationId,
    this.raffleId,
  });

  /// The raw notification id — used for markRead calls.
  final String id;

  /// Order id when targetType is ORDER; shows "View order details".
  final String? orderId;

  /// Whether this notification links to an order the user can open.
  bool get hasOrderTarget => orderId != null;

  /// targetType TICKET or USER_TICKET; "View my ticket" opens the list.
  final bool hasTicketTarget;

  /// Activation id when targetType is ACTIVATION; shows "View activation".
  final String? activationId;

  /// Whether this notification links to an activation the user can open.
  bool get hasActivationTarget => activationId != null;

  /// Raffle id when targetType is RAFFLE; shows "View raffle".
  final String? raffleId;

  /// Whether this notification links to a raffle the user can open.
  bool get hasRaffleTarget => raffleId != null;

  final String title;
  final String body;

  /// Relative time: "Just now", "5m ago", "2h ago", "Yesterday", etc.
  final String formattedTimestamp;

  /// Read (readAt is set). Unread cards are tinted with [tone].
  final bool isRead;

  /// Created today (local time): grouped under "Today".
  final bool isToday;

  /// Title or body has Arabic characters: the card goes RTL with Cairo.
  final bool isArabicContent;

  /// Status colour of the notification (icon, unread tint, dot, timestamp),
  /// resolved from the open theme's roles.
  final Color tone;

  final IconData iconData;

  /// Builds a [NotificationCardModel] from the raw [NotificationModel], with
  /// colours from the open theme ([colors]).
  factory NotificationCardModel.from(
    NotificationModel n, {
    required AppThemeColors colors,
  }) {
    return NotificationCardModel(
      id: n.id,
      title: n.title,
      body: n.body,
      formattedTimestamp: _formatTimestamp(n.createdAt),
      isRead: n.isRead,
      isToday: _isToday(n.createdAt),
      isArabicContent: _isArabic(n.title, n.body),
      tone: _tone(n.color, colors),
      iconData: _iconData(n.icon),
      orderId: _orderTarget(n.targetType, n.targetId),
      hasTicketTarget: _isTicketTarget(n.targetType),
      activationId: _activationTarget(n.targetType, n.targetId),
      raffleId: _raffleTarget(n.targetType, n.targetId),
    );
  }
}

/// Order id when targetType is ORDER (e.g. a purchase), else null.
String? _orderTarget(String? targetType, String? targetId) {
  if (targetType?.toUpperCase() == 'ORDER' &&
      targetId != null &&
      targetId.isNotEmpty) {
    return targetId;
  }
  return null;
}

/// targetType TICKET or USER_TICKET; no id needed (no per-ticket deep link).
bool _isTicketTarget(String? targetType) {
  final t = targetType?.toUpperCase();
  return t == 'TICKET' || t == 'USER_TICKET';
}

/// Activation id when targetType is ACTIVATION, else null.
String? _activationTarget(String? targetType, String? targetId) {
  if (targetType?.toUpperCase() == 'ACTIVATION' &&
      targetId != null &&
      targetId.isNotEmpty) {
    return targetId;
  }
  return null;
}

/// Raffle id when targetType is RAFFLE, else null.
String? _raffleTarget(String? targetType, String? targetId) {
  if (targetType?.toUpperCase() == 'RAFFLE' &&
      targetId != null &&
      targetId.isNotEmpty) {
    return targetId;
  }
  return null;
}

/// Arabic Unicode block (U+0600–U+06FF), checked in title and body.
const _kArabicRange = r'[؀-ۿ]';

bool _isArabic(String title, String body) {
  final re = RegExp(_kArabicRange);
  return re.hasMatch(title) || re.hasMatch(body);
}

/// API colour → theme role: DEFAULT is the brand colour (pink in FWZ,
/// the event theme's accent in events).
Color _tone(NotificationColor color, AppThemeColors c) {
  switch (color) {
    case NotificationColor.info:
      return c.info;
    case NotificationColor.success:
      return c.success;
    case NotificationColor.warning:
      return c.warning;
    case NotificationColor.danger:
      return c.danger;
    default:
      return c.brand;
  }
}

/// Icon glyph from NotificationIcon enum.
IconData _iconData(NotificationIcon icon) {
  switch (icon) {
    case NotificationIcon.account:
      return PhosphorIconsRegular.userCircle;
    case NotificationIcon.ticket:
      return PhosphorIconsRegular.ticket;
    case NotificationIcon.payment:
      return PhosphorIconsRegular.wallet;
    case NotificationIcon.event:
      return PhosphorIconsRegular.calendarCheck;
    default:
      return PhosphorIconsRegular.info; // system + unknown
  }
}

bool _isToday(String createdAt) {
  final date = DateTime.tryParse(createdAt)?.toLocal();
  if (date == null) return false;
  final now = DateTime.now();
  return date.year == now.year &&
      date.month == now.month &&
      date.day == now.day;
}

/// Relative timestamp string.
String _formatTimestamp(String createdAt) {
  try {
    final date = DateTime.parse(createdAt).toLocal();
    final diff = DateTime.now().difference(date);
    final l10n = appL10n();
    if (diff.inMinutes < 1) return l10n.notifJustNow;
    if (diff.inMinutes < 60) return l10n.notifMinutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return l10n.notifHoursAgo(diff.inHours);
    if (diff.inDays == 1) return l10n.notifYesterday;
    if (diff.inDays < 7) return l10n.notifDaysAgo(diff.inDays);
    return '${date.day}/${date.month}/${date.year}';
  } catch (_) {
    return '';
  }
}
