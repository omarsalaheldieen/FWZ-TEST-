/// How the recipient is identified for a ticket transfer.
enum TicketTransferMethod {
  username,
  qr;

  /// Exact string the backend expects in the `method` field.
  String get apiValue => switch (this) {
    TicketTransferMethod.username => 'USERNAME',
    TicketTransferMethod.qr => 'QR',
  };
}

class TicketTransferRecipient {
  final String id;
  final String displayName;
  final String firstName;
  final String lastName;
  final String? avatar;

  const TicketTransferRecipient({
    required this.id,
    required this.displayName,
    required this.firstName,
    required this.lastName,
    this.avatar,
  });

  factory TicketTransferRecipient.fromJson(Map<String, dynamic> json) =>
      TicketTransferRecipient(
        id: json['id'] as String? ?? '',
        displayName: json['displayName'] as String? ?? '',
        firstName: json['firstName'] as String? ?? '',
        lastName: json['lastName'] as String? ?? '',
        avatar: (json['avatar'] as String?)?.isNotEmpty == true
            ? json['avatar'] as String
            : null,
      );
}

/// POST /user-tickets/:id/transfer result.
class TicketTransferResult {
  final String status;
  final String sourceUserTicketId;
  final String recipientUserTicketId;
  final String transferredAt;
  final TicketTransferRecipient recipient;

  const TicketTransferResult({
    required this.status,
    required this.sourceUserTicketId,
    required this.recipientUserTicketId,
    required this.transferredAt,
    required this.recipient,
  });

  factory TicketTransferResult.fromJson(Map<String, dynamic> json) =>
      TicketTransferResult(
        status: json['status'] as String? ?? '',
        sourceUserTicketId: json['sourceUserTicketId'] as String? ?? '',
        recipientUserTicketId: json['recipientUserTicketId'] as String? ?? '',
        transferredAt: json['transferredAt'] as String? ?? '',
        recipient: TicketTransferRecipient.fromJson(
          json['recipient'] as Map<String, dynamic>? ?? {},
        ),
      );
}
