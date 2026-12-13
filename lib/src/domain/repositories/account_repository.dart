import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/account/account_entity.dart';

abstract interface class AccountRepository {
  /// The account signed in, else a new guest: the app always has one.
  Future<Result<AccountEntity>> start();

  void watch(void Function(AccountEntity account) onAccount);

  void stopWatching();

  /// Back to a new guest.
  Future<Result<AccountEntity>> signOut();
}
