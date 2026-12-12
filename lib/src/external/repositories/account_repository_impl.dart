import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../../domain/dto/entities/account/account_entity.dart';
import '../../domain/failures/account_failure.dart';
import '../../domain/repositories/account_repository.dart';

class AccountRepositoryImpl implements AccountRepository {
  AccountRepositoryImpl(this.auth);

  final AuthAdapter auth;

  StreamSubscription<AuthUserEntity?>? _watching;

  @override
  Future<Result<AccountEntity>> start() async {
    final current = await auth.session.currentUser();
    if (current.isFailure) {
      return Result.failure(current.failure);
    }
    final user = current.success;
    if (user != null) {
      return Result.success(_accountOf(user));
    }
    return _continueAsGuest();
  }

  @override
  void watch(void Function(AccountEntity account) onAccount) {
    stopWatching();
    _watching = auth.session.watchUser().listen((user) {
      if (user != null) {
        onAccount(_accountOf(user));
      }
    });
  }

  @override
  void stopWatching() {
    unawaited(_watching?.cancel());
    _watching = null;
  }

  @override
  Future<Result<AccountEntity>> signOut() async {
    final signedOut = await auth.session.signOut();
    if (signedOut.isFailure) {
      return Result.failure(signedOut.failure);
    }
    return _continueAsGuest();
  }

  Future<Result<AccountEntity>> _continueAsGuest() async {
    final guest = auth.guest;
    if (guest == null) {
      return Result.failure(AccountUnavailableFailure(StackTrace.current));
    }
    final user = await guest.continueAsGuest();
    if (user.isFailure) {
      return Result.failure(user.failure);
    }
    return Result.success(_accountOf(user.success));
  }

  static AccountEntity _accountOf(AuthUserEntity user) => AccountEntity(
    id: user.id,
    email: user.email,
    displayName: user.displayName,
    isGuest: user.isGuest,
    isEmailVerified: user.isEmailVerified,
  );
}
