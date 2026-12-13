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
    repository.watch(
      (account) => store.state = AccountStoreState.success(account),
    );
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

  void close() => repository.stopWatching();
}
