/// Server event names; mirrors the backend's wire-events constants.
abstract final class RealtimeEvents {
  /// Sent to `activation:{id}` — something moved in that queue.
  /// Payload: { activationId, status }. Re-fetch what you show.
  static const queueUpdated = 'queue.updated';

  /// Sent to `user:{userId}`: your participation changed.
  /// Payload: { participationId, activationId, status, result }.
  static const participationUpdated = 'participation.updated';

  /// Sent to `user:{userId}`: the full score state { eventId, points, rank }
  /// for one event, applied directly when it is the selected event.
  static const scoreUpdated = 'score.updated';

  /// Sent to `leaderboard:event:{eventId}` (join via
  /// LeaderboardProvider.watch). Payload: { eventDayId, items[] }, no `me`.
  static const leaderboardUpdated = 'leaderboard.updated';

  /// Sent to `user:{userId}`: the user was drawn in a raffle ("drawn" is not
  /// "won"). Display-only payload, applied directly.
  static const raffleDrawn = 'raffle.drawn';
}

/// Room name builders. `user:{userId}` is joined automatically by the
/// server at handshake — never subscribe/unsubscribe it from the client.
abstract final class RealtimeRooms {
  static String activation(String activationId) => 'activation:$activationId';

  /// Live leaderboard of one event.
  static String leaderboardEvent(String eventId) =>
      'leaderboard:event:$eventId';
}

/// Socket lifecycle / subscribe-ack error codes (backend realtime doc).
abstract final class RealtimeErrorCodes {
  /// Bad/expired token at handshake — arrives via connect_error.
  /// Action: refresh token, reconnect.
  static const unauthenticated = 'UNAUTHENTICATED';

  /// Not allowed in that room. Action: do NOT retry.
  static const forbidden = 'FORBIDDEN';

  /// Room name doesn't match a known pattern. Fix the builder.
  static const invalidRoom = 'INVALID_ROOM';

  /// The activation/booth in the name doesn't exist.
  static const roomNotFound = 'ROOM_NOT_FOUND';
}
