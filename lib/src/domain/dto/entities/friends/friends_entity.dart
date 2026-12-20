import 'friend_request_entity.dart';
import 'player_entity.dart';

class FriendsEntity {
  const FriendsEntity({
    required this.friendCode,
    required this.sharesPractice,
    this.friends = const [],
    this.requests = const [],
  });

  final String friendCode;

  final bool sharesPractice;

  final List<PlayerEntity> friends;
  final List<FriendRequestEntity> requests;
}
