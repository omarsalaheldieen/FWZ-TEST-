import 'package:fwz/data/models/common/page_meta.dart';

class RaffleDrawUserRef {
  final String id;
  final String username;
  final String? displayName;
  final String? avatar;

  const RaffleDrawUserRef({
    required this.id,
    required this.username,
    this.displayName,
    this.avatar,
  });

  /// displayName, or username when it's blank.
  String get label => (displayName != null && displayName!.trim().isNotEmpty)
      ? displayName!.trim()
      : username;

  factory RaffleDrawUserRef.fromJson(Map<String, dynamic> json) {
    return RaffleDrawUserRef(
      id: json['id'] as String? ?? '',
      username: json['username'] as String? ?? '',
      // Non-string values (the API docs show `{}`) become null.
      displayName: json['displayName'] is String
          ? json['displayName'] as String
          : null,
      avatar: json['avatar'] is String ? json['avatar'] as String : null,
    );
  }
}

class RaffleDrawPrizeRef {
  final String id;
  final String name;
  final int quantity;
  final int remaining;

  const RaffleDrawPrizeRef({
    required this.id,
    required this.name,
    required this.quantity,
    required this.remaining,
  });

  factory RaffleDrawPrizeRef.fromJson(Map<String, dynamic> json) {
    return RaffleDrawPrizeRef(
      id: json['id'] as String? ?? '',
      name: (json['name'] as String? ?? '').trim(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      remaining: (json['remaining'] as num?)?.toInt() ?? 0,
    );
  }
}

enum RaffleDrawEntryStatus {
  drawn,
  won,
  lost,
  reported,
  unknown;

  static RaffleDrawEntryStatus fromString(String? raw) {
    switch ((raw ?? '').toUpperCase()) {
      case 'DRAWN':
        return RaffleDrawEntryStatus.drawn;
      case 'WON':
        return RaffleDrawEntryStatus.won;
      case 'LOST':
        return RaffleDrawEntryStatus.lost;
      case 'REPORTED':
        return RaffleDrawEntryStatus.reported;
      default:
        return RaffleDrawEntryStatus.unknown;
    }
  }
}

/// One drawn pool member for one prize (Raffle Draws staff desk).
class RaffleDrawEntryModel {
  final String id;
  final String drawId;
  final String raffleId;
  final RaffleDrawEntryStatus status;
  final bool verified;
  final bool winnable;
  final String? note;
  final RaffleDrawUserRef? user;
  final RaffleDrawPrizeRef? prize;
  final DateTime? createdAt;

  const RaffleDrawEntryModel({
    required this.id,
    required this.drawId,
    required this.raffleId,
    required this.status,
    required this.verified,
    required this.winnable,
    this.note,
    this.user,
    this.prize,
    this.createdAt,
  });

  /// Still DRAWN (pending); WON/LOST/REPORTED are final.
  bool get isPending => status == RaffleDrawEntryStatus.drawn;

  factory RaffleDrawEntryModel.fromJson(Map<String, dynamic> json) {
    return RaffleDrawEntryModel(
      id: json['id'] as String? ?? '',
      drawId: json['drawId'] as String? ?? '',
      raffleId: json['raffleId'] as String? ?? '',
      status: RaffleDrawEntryStatus.fromString(json['status'] as String?),
      verified: json['verified'] as bool? ?? false,
      winnable: json['winnable'] as bool? ?? false,
      note: json['note'] is String ? json['note'] as String : null,
      user: json['user'] != null
          ? RaffleDrawUserRef.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      prize: json['prize'] != null
          ? RaffleDrawPrizeRef.fromJson(json['prize'] as Map<String, dynamic>)
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }
}

/// GET /raffle-draws/cards page: entries plus pagination meta.
class RaffleDrawCardsPageModel {
  final List<RaffleDrawEntryModel> items;
  final PageMeta meta;

  const RaffleDrawCardsPageModel({required this.items, required this.meta});

  factory RaffleDrawCardsPageModel.fromJson(Map<String, dynamic> json) {
    final list = json['data'] as List<dynamic>? ?? [];
    return RaffleDrawCardsPageModel(
      items: list
          .map((e) => RaffleDrawEntryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      meta: PageMeta.fromJson(
        json['meta'] as Map<String, dynamic>? ?? {},
        defaultLimit: 20,
      ),
    );
  }
}
