import 'friend_request_entity.dart';
import 'player_entity.dart';

class FriendsEntity {
  const FriendsEntity({
    required this.friendCode,
    required this.sharesPractice,
    this.friends = const [],
    this.requests = const [],
  });

  /// Given to someone by hand, to be found by: there is no search by name or
  /// email.
  final String friendCode;

  /// Whether friends see what was practised: off until turned on.
  final bool sharesPractice;

  final List<PlayerEntity> friends;
  final List<FriendRequestEntity> requests;
}
