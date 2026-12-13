import 'player_entity.dart';

class FriendRequestEntity {
  const FriendRequestEntity({
    required this.id,
    required this.player,
    required this.sentAt,
    required this.isFromMe,
  });

  final String id;

  /// The other one, whoever asked.
  final PlayerEntity player;

  final DateTime sentAt;
  final bool isFromMe;
}
