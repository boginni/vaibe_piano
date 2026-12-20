import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/account/account_entity.dart';
import 'package:vaibe_piano/src/ui/account/controllers/account_controller.dart';
import 'package:vaibe_piano/src/ui/account/controllers/account_store.dart';

import '../../../fakes/fake_repositories.dart';

void main() {
  late FakeAccountRepository repository;
  late AccountStore store;
  late AccountController controller;

  setUp(() {
    repository = FakeAccountRepository();
    store = AccountStore();
    controller = AccountController(repository, store: store);
  });

  AccountEntity? shown() => switch (store.state) {
    AccountStoreSuccessState(:final account) => account,
    _ => null,
  };

  test(
    'given the app opening '
    'when the account starts '
    'then the guest is shown, and a sign-in later shows its account',
    () async {
      await controller.init();
      expect(shown()?.isGuest, isTrue);

      repository.accounts.add(
        const Result.success(
          AccountEntity(id: 'ana', email: 'ana@example.com'),
        ),
      );
      await pumpEventQueue();

      expect(shown()?.email, 'ana@example.com');
    },
  );

  test('given someone signed in '
      'when they sign out '
      'then a new guest is shown', () async {
    await controller.init();

    await controller.signOut();

    expect(repository.signOuts, 1);
    expect(shown()?.id, 'guest-2');
  });
}
