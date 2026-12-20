import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/settings/settings_entity.dart';

class SettingsStore extends ChangeNotifier
    implements ValueListenable<SettingsStoreState> {
  SettingsStoreState _state = SettingsStoreState.initial();

  SettingsStoreState get state => _state;

  set state(SettingsStoreState newState) {
    if (identical(newState, _state)) {
      return;
    }

    _state = newState;
    notifyListeners();
  }

  @override
  SettingsStoreState get value => _state;
}

sealed class SettingsStoreState {
  const SettingsStoreState();

  factory SettingsStoreState.initial() = SettingsStoreInitialState;

  factory SettingsStoreState.loading() = SettingsStoreLoadingState;

  factory SettingsStoreState.failure(Failure failure) =
      SettingsStoreFailureState;

  factory SettingsStoreState.success(SettingsEntity settings) =
      SettingsStoreSuccessState;
}

final class SettingsStoreInitialState extends SettingsStoreState {
  const SettingsStoreInitialState();
}

final class SettingsStoreLoadingState extends SettingsStoreState {
  const SettingsStoreLoadingState();
}

final class SettingsStoreFailureState extends SettingsStoreState {
  const SettingsStoreFailureState(this.failure);

  final Failure failure;
}

final class SettingsStoreSuccessState extends SettingsStoreState {
  const SettingsStoreSuccessState(this.settings);

  final SettingsEntity settings;
}
