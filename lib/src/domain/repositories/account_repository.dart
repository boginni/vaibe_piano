import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/account/account_entity.dart';

abstract interface class AccountRepository {
  Future<Result<AccountEntity>> start();

  void watch(void Function(AccountEntity account) onAccount);

  void stopWatching();

  Future<Result<AccountEntity>> signOut();
}
