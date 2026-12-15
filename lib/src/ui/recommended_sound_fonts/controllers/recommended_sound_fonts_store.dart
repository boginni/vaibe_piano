import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/recommended_sound_fonts/recommended_sound_fonts_entity.dart';

class RecommendedSoundFontsStore extends ChangeNotifier
    implements ValueListenable<RecommendedSoundFontsStoreState> {
  RecommendedSoundFontsStoreState _state =
      RecommendedSoundFontsStoreState.initial();
  Failure? _browserFailure;

  RecommendedSoundFontsStoreState get state => _state;

  set state(RecommendedSoundFontsStoreState value) {
    _state = value;
    notifyListeners();
  }

  /// A website that couldn't be opened.
  Failure? get browserFailure => _browserFailure;

  set browserFailure(Failure? value) {
    _browserFailure = value;
    notifyListeners();
  }

  @override
  RecommendedSoundFontsStoreState get value => _state;
}

sealed class RecommendedSoundFontsStoreState {
  const RecommendedSoundFontsStoreState();

  factory RecommendedSoundFontsStoreState.initial() =
      RecommendedSoundFontsStoreInitialState;

  factory RecommendedSoundFontsStoreState.loading() =
      RecommendedSoundFontsStoreLoadingState;

  factory RecommendedSoundFontsStoreState.failure(Failure failure) =
      RecommendedSoundFontsStoreFailureState;

  factory RecommendedSoundFontsStoreState.success(
    RecommendedSoundFontsEntity recommended,
  ) = RecommendedSoundFontsStoreSuccessState;
}

class RecommendedSoundFontsStoreInitialState
    extends RecommendedSoundFontsStoreState {
  const RecommendedSoundFontsStoreInitialState();
}

class RecommendedSoundFontsStoreLoadingState
    extends RecommendedSoundFontsStoreState {
  const RecommendedSoundFontsStoreLoadingState();
}

class RecommendedSoundFontsStoreFailureState
    extends RecommendedSoundFontsStoreState {
  const RecommendedSoundFontsStoreFailureState(this.failure);

  final Failure failure;
}

class RecommendedSoundFontsStoreSuccessState
    extends RecommendedSoundFontsStoreState {
  const RecommendedSoundFontsStoreSuccessState(this.recommended);

  final RecommendedSoundFontsEntity recommended;
}
