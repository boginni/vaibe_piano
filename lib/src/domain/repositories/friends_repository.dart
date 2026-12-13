import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/friends/friend_practice_entity.dart';
import '../dto/entities/friends/friend_request_entity.dart';
import '../dto/entities/friends/friends_entity.dart';

abstract interface class FriendsRepository {
  Future<Result<FriendsEntity>> load();

  Future<Result<FriendRequestEntity>> ask(String friendCode);

  Future<Result<void>> accept(String requestId);

  /// Turns down one received, or takes back one sent.
  Future<Result<void>> dismiss(String requestId);

  Future<Result<void>> remove(String playerId);

  /// Also removes them, and they can't ask again.
  Future<Result<void>> block(String playerId);

  Future<Result<void>> setSharesPractice(bool shares);

  /// Latest first, of the friends who share theirs.
  Future<Result<List<FriendPracticeEntity>>> practice();
}
