import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/friends/friend_practice_entity.dart';
import '../dto/entities/friends/friend_request_entity.dart';
import '../dto/entities/friends/friends_entity.dart';

abstract interface class FriendsRepository {
  Future<Result<FriendsEntity>> load();

  Future<Result<FriendRequestEntity>> ask(String friendCode);

  Future<Result<void>> accept(String requestId);

  Future<Result<void>> dismiss(String requestId);

  Future<Result<void>> remove(String playerId);

  Future<Result<void>> block(String playerId);

  Future<Result<void>> setSharesPractice(bool doesSharePractice);

  Future<Result<List<FriendPracticeEntity>>> practice();
}
