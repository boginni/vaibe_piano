import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../../domain/dto/entities/account/account_entity.dart';
import '../../domain/failures/account_failure.dart';
import '../../domain/repositories/account_repository.dart';
import '../dto/models/account_model.dart';

class AccountRepositoryImpl implements AccountRepository {
  const AccountRepositoryImpl(this.auth);

  final AuthAdapter auth;

  @override
  Future<Result<AccountEntity>> start() async {
    final currentUserResult = await auth.session.currentUser();

    if (currentUserResult.isFailure) {
      return Result.failure(currentUserResult.failure);
    }

    final user = currentUserResult.success;

    if (user != null) {
      return Result.success(AccountModel.fromUser(user));
    }

    final guestResult = await auth.guest?.continueAsGuest();

    if (guestResult == null) {
      return Result.failure(AccountUnavailableFailure(StackTrace.current));
    }

    if (guestResult.isFailure) {
      return Result.failure(guestResult.failure);
    }

    return Result.success(AccountModel.fromUser(guestResult.success));
  }

  @override
  Stream<Result<AccountEntity>> watch() {
    return auth.session
        .watchUser()
        .where((user) => user != null)
        .map((user) => AccountModel.fromUser(user!))
        .toResultStream();
  }

  @override
  Future<Result<AccountEntity>> signOut() async {
    final signOutResult = await auth.session.signOut();

    if (signOutResult.isFailure) {
      return Result.failure(signOutResult.failure);
    }

    final guestResult = await auth.guest?.continueAsGuest();

    if (guestResult == null) {
      return Result.failure(AccountUnavailableFailure(StackTrace.current));
    }

    if (guestResult.isFailure) {
      return Result.failure(guestResult.failure);
    }

    return Result.success(AccountModel.fromUser(guestResult.success));
  }
}
