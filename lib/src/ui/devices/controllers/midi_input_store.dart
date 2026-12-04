import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/midi_input_status_entity.dart';

class MidiInputStore extends ChangeNotifier
    implements ValueListenable<MidiInputStoreState> {
  MidiInputStoreState _state = MidiInputStoreState.initial();

  MidiInputStoreState get state => _state;

  set state(MidiInputStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  MidiInputStoreState get value => _state;
}

sealed class MidiInputStoreState {
  const MidiInputStoreState();

  factory MidiInputStoreState.initial() = MidiInputStoreInitialState;

  factory MidiInputStoreState.success(MidiInputStatusEntity status) =
      MidiInputStoreSuccessState;

  factory MidiInputStoreState.failure(
    Failure failure,
    MidiInputStatusEntity status,
  ) = MidiInputStoreFailureState;

  MidiInputStatusEntity get status;
}

class MidiInputStoreInitialState extends MidiInputStoreState {
  const MidiInputStoreInitialState();

  @override
  MidiInputStatusEntity get status => const MidiInputStatusEntity();
}

class MidiInputStoreSuccessState extends MidiInputStoreState {
  const MidiInputStoreSuccessState(this.status);

  @override
  final MidiInputStatusEntity status;
}

class MidiInputStoreFailureState extends MidiInputStoreState {
  const MidiInputStoreFailureState(this.failure, this.status);

  final Failure failure;

  @override
  final MidiInputStatusEntity status;
}
