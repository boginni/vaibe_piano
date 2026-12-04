import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/audio_output_entity.dart';

class AudioOutputStore extends ChangeNotifier
    implements ValueListenable<AudioOutputStoreState> {
  AudioOutputStoreState _state = AudioOutputStoreState.unavailable();

  AudioOutputStoreState get state => _state;

  set state(AudioOutputStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  AudioOutputStoreState get value => _state;
}

sealed class AudioOutputStoreState {
  const AudioOutputStoreState();

  factory AudioOutputStoreState.unavailable() =
      AudioOutputStoreUnavailableState;

  factory AudioOutputStoreState.ready(
    List<AudioOutputEntity> outputs,
    AudioOutputEntity? selected,
  ) = AudioOutputStoreReadyState;

  factory AudioOutputStoreState.failure(
    Failure failure,
    List<AudioOutputEntity> outputs,
    AudioOutputEntity? selected,
  ) = AudioOutputStoreFailureState;

  List<AudioOutputEntity> get outputs;

  // Null is the system default.
  AudioOutputEntity? get selected;
}

class AudioOutputStoreUnavailableState extends AudioOutputStoreState {
  const AudioOutputStoreUnavailableState();

  @override
  List<AudioOutputEntity> get outputs => const [];

  @override
  AudioOutputEntity? get selected => null;
}

class AudioOutputStoreReadyState extends AudioOutputStoreState {
  const AudioOutputStoreReadyState(this.outputs, this.selected);

  @override
  final List<AudioOutputEntity> outputs;

  @override
  final AudioOutputEntity? selected;
}

class AudioOutputStoreFailureState extends AudioOutputStoreState {
  const AudioOutputStoreFailureState(this.failure, this.outputs, this.selected);

  final Failure failure;

  @override
  final List<AudioOutputEntity> outputs;

  @override
  final AudioOutputEntity? selected;
}
