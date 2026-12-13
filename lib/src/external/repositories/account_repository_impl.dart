import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../../domain/dto/entities/account/account_entity.dart';
import '../../domain/failures/account_failure.dart';
import '../../domain/repositories/account_repository.dart';
import '../dto/models/account_model.dart';
import '../stores/account_watch_store.dart';

class AccountRepositoryImpl implements AccountRepository {
  const AccountRepositoryImpl(this.auth, {required this.store});

  final AuthAdapter auth;
  final AccountWatchStore store;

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
  void watch(void Function(AccountEntity account) onAccount) {
    stopWatching();
    store.subscription = auth.session.watchUser().listen((user) {
      if (user != null) {
        onAccount(AccountModel.fromUser(user));
      }
    });
  }

  @override
  void stopWatching() {
    unawaited(store.subscription?.cancel());
    store.subscription = null;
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
