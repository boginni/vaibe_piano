import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/levels/level_progress_entity.dart';

class LevelsStore extends ChangeNotifier
    implements ValueListenable<LevelsStoreState> {
  LevelsStoreState _state = LevelsStoreState.initial();

  LevelsStoreState get state => _state;

  set state(LevelsStoreState newState) {
    _state = newState;
    notifyListeners();
  }

  @override
  LevelsStoreState get value => _state;
}

sealed class LevelsStoreState {
  const LevelsStoreState();

  factory LevelsStoreState.initial() = LevelsStoreInitialState;

  factory LevelsStoreState.loading() = LevelsStoreLoadingState;

  factory LevelsStoreState.failure(Failure failure) = LevelsStoreFailureState;

  factory LevelsStoreState.success(List<LevelProgressEntity> levels) =
      LevelsStoreSuccessState;
}

class LevelsStoreInitialState extends LevelsStoreState {
  const LevelsStoreInitialState();
}

class LevelsStoreLoadingState extends LevelsStoreState {
  const LevelsStoreLoadingState();
}

class LevelsStoreFailureState extends LevelsStoreState {
  const LevelsStoreFailureState(this.failure);

  final Failure failure;
}

class LevelsStoreSuccessState extends LevelsStoreState {
  const LevelsStoreSuccessState(this.levels);

  final List<LevelProgressEntity> levels;

  int get stars => levels.fold(0, (sum, level) => sum + level.stars);
}
