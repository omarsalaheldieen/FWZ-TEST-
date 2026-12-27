import 'package:fwz/core/utils/hex_color.dart';
import 'package:fwz/core/utils/image_url.dart';
import 'package:material_ui/material_ui.dart';

/// APPLICATION (apply in a window) or ATTENDANCE (entered by being there).
enum RaffleType {
  application,
  attendance,
  unknown;

  static RaffleType fromString(String? raw) {
    switch ((raw ?? '').toUpperCase()) {
      case 'APPLICATION':
        return RaffleType.application;
      case 'ATTENDANCE':
        return RaffleType.attendance;
      default:
        return RaffleType.unknown;
    }
  }
}

/// How the user may apply (BOTH, JOIN, QR or NONE).
enum RaffleApplyMethod {
  both,
  join,
  qr,
  none,
  unknown;

  static RaffleApplyMethod fromString(String? raw) {
    switch ((raw ?? '').toUpperCase()) {
      case 'BOTH':
        return RaffleApplyMethod.both;
      case 'JOIN':
        return RaffleApplyMethod.join;
      case 'QR':
        return RaffleApplyMethod.qr;
      case 'NONE':
        return RaffleApplyMethod.none;
      default:
        return RaffleApplyMethod.unknown;
    }
  }
}

/// The user's state: NONE, APPLIED, DRAWN (result pending; not a win), WON
/// or LOST.
enum RaffleMyState {
  none,
  applied,
  drawn,
  won,
  lost,
  unknown;

  static RaffleMyState fromString(String? raw) {
    switch ((raw ?? '').toUpperCase()) {
      case 'NONE':
        return RaffleMyState.none;
      case 'APPLIED':
        return RaffleMyState.applied;
      case 'DRAWN':
        return RaffleMyState.drawn;
      case 'WON':
        return RaffleMyState.won;
      case 'LOST':
        return RaffleMyState.lost;
      default:
        return RaffleMyState.unknown;
    }
  }
}

/// A ticket tier that can enter the raffle (no iconColor on this endpoint).
class RaffleTicketTypeRef {
  final String id;
  final String title;

  const RaffleTicketTypeRef({required this.id, required this.title});

  factory RaffleTicketTypeRef.fromJson(Map<String, dynamic> json) {
    return RaffleTicketTypeRef(
      id: json['id'] as String? ?? '',
      title: (json['title'] as String? ?? '').trim(),
    );
  }
}

// Prize
class RafflePrizeRef {
  final String id;
  final String name;
  final int quantity;
  final int sortOrder;

  const RafflePrizeRef({
    required this.id,
    required this.name,
    required this.quantity,
    required this.sortOrder,
  });

  factory RafflePrizeRef.fromJson(Map<String, dynamic> json) {
    return RafflePrizeRef(
      id: json['id'] as String? ?? '',
      name: (json['name'] as String? ?? '').trim(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }
}

/// GET /raffles item. Trust the server's [isOpen] for openness; the dates
/// only drive countdown copy.
class RaffleModel {
  final String id;
  final String eventId;
  final String title;
  final RaffleType type;
  final bool allowJoin;
  final bool allowQr;
  final DateTime? applyStartAt;
  final DateTime? applyEndAt;
  final String? winScreenMessage;
  final String? howToWin;
  final String? image;
  final String? thumbnail;
  final bool hasFlicker;
  final String? flickerColorPrimary;
  final String? flickerColorSecondary;
  final bool isActive;
  final bool isVisible;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<RaffleTicketTypeRef> ticketTypes;
  final List<RafflePrizeRef> prizes;
  final RaffleApplyMethod applyMethod;
  final bool isOpen;
  final RaffleMyState myState;

  /// Raw server value behind [myState] (kept for unknown values).
  final String rawMyState;

  /// Server prize count; read [prizeCount], which falls back to the list.
  final int? _prizeCount;

  /// Detail only; its shape isn't confirmed yet, so it stays untyped.
  final dynamic announcement;

  /// Apply/scan response only: `ALREADY_APPLIED_TODAY` for a repeat apply
  /// today; absent for a fresh apply.
  final String? result;

  /// The apply/scan was a repeat for today.
  bool get wasAlreadyAppliedToday =>
      result == RaffleApplyResultCode.alreadyAppliedToday;

  const RaffleModel({
    required this.id,
    required this.eventId,
    required this.title,
    required this.type,
    required this.allowJoin,
    required this.allowQr,
    this.applyStartAt,
    this.applyEndAt,
    this.winScreenMessage,
    this.howToWin,
    this.image,
    this.thumbnail,
    required this.hasFlicker,
    this.flickerColorPrimary,
    this.flickerColorSecondary,
    required this.isActive,
    required this.isVisible,
    this.createdAt,
    this.updatedAt,
    this.ticketTypes = const [],
    this.prizes = const [],
    required this.applyMethod,
    required this.isOpen,
    required this.myState,
    this.rawMyState = '',
    int? prizeCount,
    this.applicationCount,
    this.announcement,
    this.result,
  }) : _prizeCount = prizeCount;

  // Art
  /// Cover art: full image first, thumbnail as fallback.
  String? get displayImage => image ?? thumbnail;

  Color? get flickerPrimaryColor => parseHexColor(flickerColorPrimary);
  Color? get flickerSecondaryColor => parseHexColor(flickerColorSecondary);

  // Prizes
  /// Prizes by sortOrder, with ties kept in list order.
  List<RafflePrizeRef> get sortedPrizes {
    final indexed = prizes.asMap().entries.toList()
      ..sort((a, b) {
        final byOrder = a.value.sortOrder.compareTo(b.value.sortOrder);
        return byOrder != 0 ? byOrder : a.key.compareTo(b.key);
      });
    return indexed.map((e) => e.value).toList();
  }

  /// Distinct prize rows (the server count, else the list length).
  int get prizeCount => _prizeCount ?? prizes.length;

  /// Number of entries; null when unknown (not the same as 0).
  final int? applicationCount;

  /// Total units across all prize rows.
  int get totalPrizeQuantity =>
      prizes.fold<int>(0, (sum, p) => sum + p.quantity);

  // State
  /// Entered by any path (applied, drawn, won or lost): the My Raffles filter.
  bool get hasEntered =>
      myState == RaffleMyState.applied ||
      myState == RaffleMyState.drawn ||
      myState == RaffleMyState.won ||
      myState == RaffleMyState.lost;

  /// Entered and still waiting for a result (applied or drawn).
  bool get isAwaitingDraw =>
      myState == RaffleMyState.applied || myState == RaffleMyState.drawn;

  /// The draw has produced a published result for this user.
  bool get hasResult =>
      myState == RaffleMyState.won || myState == RaffleMyState.lost;

  /// Can apply in-app right now (active, open, not entered, join allowed).
  /// The tier lock is checked by the caller.
  bool get canApplyNow =>
      isActive && isEnterable && isOpen && !hasEntered && allowJoin;

  /// Has an apply mechanism at all (APPLICATION with join or QR allowed),
  /// regardless of openness or tier lock.
  bool get isEnterable =>
      type == RaffleType.application &&
      applyMethod != RaffleApplyMethod.none &&
      (allowJoin || allowQr);

  /// Shown in lists when visible; inactive raffles still show, dimmed.
  bool get isListable => isVisible;

  /// The apply window hasn't started (for "Opens in" copy only).
  bool get isUpcoming {
    final start = applyStartAt;
    if (start == null) return false;
    return DateTime.now().toUtc().isBefore(start.toUtc());
  }

  /// [applyEndAt] has passed (a client-side check on top of [isOpen]).
  bool get isEndedByDate {
    final end = applyEndAt;
    if (end == null) return false;
    return DateTime.now().toUtc().isAfter(end.toUtc());
  }

  /// Neither apply date is set: show no timer and no button.
  bool get hasNoApplyWindow => applyStartAt == null && applyEndAt == null;

  /// The apply window is over by date. Inactive raffles and raffles without
  /// a window never count as ended.
  bool get isEnded => isActive && isEndedByDate;

  factory RaffleModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) =>
        v == null ? null : DateTime.tryParse(v as String);

    return RaffleModel(
      id: json['id'] as String,
      eventId: json['eventId'] as String? ?? '',
      title: (json['title'] as String? ?? '').trim(),
      type: RaffleType.fromString(json['type'] as String?),
      allowJoin: json['allowJoin'] as bool? ?? false,
      allowQr: json['allowQr'] as bool? ?? false,
      applyStartAt: parseDate(json['applyStartAt']),
      applyEndAt: parseDate(json['applyEndAt']),
      winScreenMessage: json['winScreenMessage'] as String?,
      howToWin: json['howToWin'] as String?,
      image: resolveImageUrl(json['image']),
      thumbnail: resolveImageUrl(json['thumbnail']),
      hasFlicker: json['hasFlicker'] as bool? ?? false,
      flickerColorPrimary: json['flickerColorPrimary'] as String?,
      flickerColorSecondary: json['flickerColorSecondary'] as String?,
      isActive: json['isActive'] as bool? ?? false,
      isVisible: json['isVisible'] as bool? ?? true,
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
      ticketTypes: (json['ticketTypes'] as List<dynamic>? ?? [])
          .map((e) => RaffleTicketTypeRef.fromJson(e as Map<String, dynamic>))
          .toList(),
      prizes: (json['prizes'] as List<dynamic>? ?? [])
          .map((e) => RafflePrizeRef.fromJson(e as Map<String, dynamic>))
          .toList(),
      applyMethod: RaffleApplyMethod.fromString(json['applyMethod'] as String?),
      isOpen: json['isOpen'] as bool? ?? false,
      myState: RaffleMyState.fromString(json['myState'] as String?),
      rawMyState: json['myState'] as String? ?? '',
      prizeCount: (json['prizeCount'] as num?)?.toInt(),
      applicationCount: (json['applicationCount'] as num?)?.toInt(),
      announcement: json['announcement'],
      result: json['result'] as String?,
    );
  }
}

/// Known [RaffleModel.result] values (raw strings; unknown = a fresh apply).
class RaffleApplyResultCode {
  RaffleApplyResultCode._();

  static const alreadyAppliedToday = 'ALREADY_APPLIED_TODAY';
}
