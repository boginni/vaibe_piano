import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/sound/sound_entity.dart';
import '../../../domain/dto/entities/sound/sound_font_entity.dart';
import '../../../domain/dto/entities/sound/sound_font_preview_entity.dart';

/// A SoundFont shown before it is added; `initial` while none is.
class SoundFontPreviewStore extends ChangeNotifier
    implements ValueListenable<SoundFontPreviewStoreState> {
  SoundFontPreviewStoreState _state = SoundFontPreviewStoreState.initial();
  bool _shown = false;
  SoundEntity? _hearing;

  SoundFontPreviewStoreState get state => _state;

  set state(SoundFontPreviewStoreState value) {
    _state = value;
    notifyListeners();
  }

  /// Whether its dialog is up, so that a second file shows in it.
  bool get shown => _shown;

  set shown(bool value) {
    _shown = value;
    notifyListeners();
  }

  /// The sound held to be heard.
  SoundEntity? get hearing => _hearing;

  set hearing(SoundEntity? value) {
    _hearing = value;
    notifyListeners();
  }

  SoundFontEntity? get soundFont => switch (_state) {
    SoundFontPreviewStoreInitialState() => null,
    SoundFontPreviewStoreLoadingState(:final soundFont) => soundFont,
    SoundFontPreviewStoreFailureState(:final soundFont) => soundFont,
    SoundFontPreviewStoreSuccessState(:final preview) => preview.soundFont,
  };

  @override
  SoundFontPreviewStoreState get value => _state;
}

sealed class SoundFontPreviewStoreState {
  const SoundFontPreviewStoreState();

  factory SoundFontPreviewStoreState.initial() =
      SoundFontPreviewStoreInitialState;

  factory SoundFontPreviewStoreState.loading(SoundFontEntity soundFont) =
      SoundFontPreviewStoreLoadingState;

  factory SoundFontPreviewStoreState.failure(
    SoundFontEntity soundFont,
    Failure failure,
  ) = SoundFontPreviewStoreFailureState;

  factory SoundFontPreviewStoreState.success(SoundFontPreviewEntity preview) =>
      SoundFontPreviewStoreSuccessState(preview: preview, failure: null);
}

class SoundFontPreviewStoreInitialState extends SoundFontPreviewStoreState {
  const SoundFontPreviewStoreInitialState();
}

class SoundFontPreviewStoreLoadingState extends SoundFontPreviewStoreState {
  const SoundFontPreviewStoreLoadingState(this.soundFont);

  final SoundFontEntity soundFont;
}

class SoundFontPreviewStoreFailureState extends SoundFontPreviewStoreState {
  const SoundFontPreviewStoreFailureState(this.soundFont, this.failure);

  final SoundFontEntity soundFont;
  final Failure failure;
}

class SoundFontPreviewStoreSuccessState extends SoundFontPreviewStoreState {
  const SoundFontPreviewStoreSuccessState({
    required this.preview,
    required this.failure,
  });

  final SoundFontPreviewEntity preview;

  /// A sound that couldn't be heard.
  final Failure? failure;

  SoundFontPreviewStoreSuccessState copyWith({required Failure? failure}) {
    return SoundFontPreviewStoreSuccessState(
      preview: preview,
      failure: failure,
    );
  }
}
