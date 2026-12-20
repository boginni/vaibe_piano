import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/account/account_entity.dart';
import '../../../domain/repositories/account_repository.dart';
import 'account_store.dart';

class AccountController {
  const AccountController(this.repository, {required this.store});

  final AccountRepository repository;
  final AccountStore store;

  Future<void> init() async {
    store.state = AccountStoreState.loading();

    final startResult = await repository.start();

    if (startResult.isFailure) {
      store.state = AccountStoreState.failure(startResult.failure);

      startResult.failure.throwError();
    }

    store.state = AccountStoreState.success(startResult.success);
    await store.subscription?.cancel();
    store.subscription = repository.watch().listen(_showAccount);
  }

  void _showAccount(Result<AccountEntity> accountResult) {
    if (accountResult.isFailure) {
      store.state = AccountStoreState.failure(accountResult.failure);
      accountResult.failure.throwError();
    }

    store.state = AccountStoreState.success(accountResult.success);
  }

  Future<void> signOut() async {
    store.state = AccountStoreState.loading();

    final signOutResult = await repository.signOut();

    if (signOutResult.isFailure) {
      store.state = AccountStoreState.failure(signOutResult.failure);
      signOutResult.failure.throwError();
    }

    store.state = AccountStoreState.success(signOutResult.success);
  }

  Future<void> close() async {
    await store.subscription?.cancel();
    store.subscription = null;
  }
}
