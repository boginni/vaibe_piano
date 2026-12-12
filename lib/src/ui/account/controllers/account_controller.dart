import '../../../domain/repositories/account_repository.dart';
import 'account_store.dart';

class AccountController {
  const AccountController(this.repository, {required this.store});

  final AccountRepository repository;
  final AccountStore store;

  Future<void> init() async {
    store.state = AccountStoreState.loading();
    final started = await repository.start();
    if (started.isFailure) {
      store.state = AccountStoreState.failure(started.failure);
      started.failure.throwError();
    }
    store.state = AccountStoreState.ready(started.success);
    repository.watch(
      (account) => store.state = AccountStoreState.ready(account),
    );
  }

  Future<void> signOut() async {
    store.state = AccountStoreState.loading();
    final signedOut = await repository.signOut();
    if (signedOut.isFailure) {
      store.state = AccountStoreState.failure(signedOut.failure);
      signedOut.failure.throwError();
    }
    store.state = AccountStoreState.ready(signedOut.success);
  }

  void close() => repository.stopWatching();
}
