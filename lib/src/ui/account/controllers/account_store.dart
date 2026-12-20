import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/account/account_entity.dart';

class AccountStore extends ChangeNotifier
    implements ValueListenable<AccountStoreState> {
  AccountStoreState _state = AccountStoreState.initial();
  StreamSubscription<Result<AccountEntity>>? subscription;

  AccountStoreState get state => _state;

  set state(AccountStoreState newState) {
    if (identical(newState, _state)) {
      return;
    }

    _state = newState;
    notifyListeners();
  }

  @override
  AccountStoreState get value => _state;
}

sealed class AccountStoreState {
  const AccountStoreState();

  factory AccountStoreState.initial() = AccountStoreInitialState;

  factory AccountStoreState.loading() = AccountStoreLoadingState;

  factory AccountStoreState.failure(Failure failure) = AccountStoreFailureState;

  factory AccountStoreState.success(AccountEntity account) =
      AccountStoreSuccessState;
}

final class AccountStoreInitialState extends AccountStoreState {
  const AccountStoreInitialState();
}

final class AccountStoreLoadingState extends AccountStoreState {
  const AccountStoreLoadingState();
}

final class AccountStoreFailureState extends AccountStoreState {
  const AccountStoreFailureState(this.failure);

  final Failure failure;
}

final class AccountStoreSuccessState extends AccountStoreState {
  const AccountStoreSuccessState(this.account);

  final AccountEntity account;
}
