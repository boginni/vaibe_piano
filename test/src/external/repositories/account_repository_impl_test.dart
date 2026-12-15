import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:feature_auth_sandbox/feature_auth_sandbox.dart';
import 'package:vaibe_piano/src/external/stores/account_watch_store.dart';
import 'package:vaibe_piano/src/domain/dto/entities/account/account_entity.dart';
import 'package:vaibe_piano/src/external/repositories/account_repository_impl.dart';

void main() {
  late AuthAdapter auth;
  late AccountRepositoryImpl repository;

  setUp(() {
    auth = createSandboxAuthAdapter(
      InMemoryAuthSessionDatasource(),
      SandboxAuthDatasource(
        SandboxAccountsDatasource(InMemoryAuthSessionDatasource()),
        store: SandboxAuthStore(),
        onMessageSent: (_) {},
      ),
    );
    repository = AccountRepositoryImpl(auth, store: AccountWatchStore());
  });

  tearDown(() => repository.stopWatching());

  test('given no one signed in '
      'when the account starts '
      'then the app goes on as a guest', () async {
    final account = (await repository.start()).success;

    expect(account.isGuest, isTrue);
  });

  test('given a guest already '
      'when the account starts again '
      'then it is the same guest', () async {
    final first = (await repository.start()).success;

    expect((await repository.start()).success, first);
  });

  test('given a guest '
      'when they sign in with an account '
      'then the account watched is theirs', () async {
    await repository.start();
    final seen = <AccountEntity>[];
    repository.watch(seen.add);

    await auth.emailPassword!.signUp('ana@example.com', 'secret123');
    await pumpEventQueue();

    expect(seen.last.email, 'ana@example.com');
    expect(seen.last.isGuest, isFalse);
  });

  test('given someone signed in '
      'when they sign out '
      'then the app goes on as a new guest', () async {
    final guest = (await repository.start()).success;
    await auth.emailPassword!.signUp('ana@example.com', 'secret123');

    final after = (await repository.signOut()).success;

    expect(after.isGuest, isTrue);
    expect(after.id, isNot(guest.id));
  });
}
