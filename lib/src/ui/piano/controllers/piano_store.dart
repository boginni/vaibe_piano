import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/instrument_entity.dart';
import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/piano_control.dart';
import '../../../domain/dto/entities/piano_range.dart';

class PianoStore extends ChangeNotifier
    implements ValueListenable<PianoStoreState> {
  PianoStoreState _state = PianoStoreState.initial();

  PianoStoreState get state => _state;

  set state(PianoStoreState value) {
    if (identical(value, _state)) {
      return;
    }
    _state = value;
    notifyListeners();
  }

  @override
  PianoStoreState get value => _state;
}

sealed class PianoStoreState {
  const PianoStoreState();

  factory PianoStoreState.initial() = PianoStoreInitialState;

  factory PianoStoreState.loading() = PianoStoreLoadingState;

  factory PianoStoreState.failure(Failure failure) = PianoStoreFailureState;

  factory PianoStoreState.ready({
    required List<InstrumentEntity> instruments,
    required InstrumentEntity instrument,
    Failure? failure,
  }) {
    return PianoStoreReadyState(
      instruments: instruments,
      instrument: instrument,
      loadingInstrument: null,
      pressedNotes: const {},
      pedalDown: false,
      controls: {
        for (final control in PianoControl.values) control: control.initial,
      },
      pitchBend: 0,
      failure: failure,
    );
  }
}

class PianoStoreInitialState extends PianoStoreState {
  const PianoStoreInitialState();
}

class PianoStoreLoadingState extends PianoStoreState {
  const PianoStoreLoadingState();
}

class PianoStoreFailureState extends PianoStoreState {
  const PianoStoreFailureState(this.failure);

  final Failure failure;
}

class PianoStoreReadyState extends PianoStoreState {
  const PianoStoreReadyState({
    required this.instruments,
    required this.instrument,
    required this.loadingInstrument,
    required this.pressedNotes,
    required this.pedalDown,
    required this.controls,
    required this.pitchBend,
    required this.failure,
  });

  static const _unchanged = Object();

  final List<InstrumentEntity> instruments;
  final InstrumentEntity instrument;
  final InstrumentEntity? loadingInstrument;
  final Set<int> pressedNotes;
  final bool pedalDown;
  final Map<PianoControl, double> controls;
  final double pitchBend;

  // A problem the piano keeps playing through.
  final Failure? failure;

  PianoStoreReadyState after(MidiEvent event) {
    return switch (event) {
      NoteOn(:final note) =>
        PianoRange.contains(note) && !pressedNotes.contains(note)
            ? copyWith(pressedNotes: {...pressedNotes, note})
            : this,
      NoteOff(:final note) =>
        pressedNotes.contains(note)
            ? copyWith(pressedNotes: {...pressedNotes}..remove(note))
            : this,
      SustainPedal(:final pressed) =>
        pressed == pedalDown ? this : copyWith(pedalDown: pressed),
      ControlChange(:final control, :final value) => copyWith(
        controls: {...controls, control: value},
      ),
      PitchBend(:final amount) => copyWith(pitchBend: amount),
    };
  }

  PianoStoreReadyState released() => copyWith(
    pressedNotes: const {},
    pedalDown: false,
    pitchBend: 0,
  );

  PianoStoreReadyState copyWith({
    List<InstrumentEntity>? instruments,
    InstrumentEntity? instrument,
    Object? loadingInstrument = _unchanged,
    Set<int>? pressedNotes,
    bool? pedalDown,
    Map<PianoControl, double>? controls,
    double? pitchBend,
    Object? failure = _unchanged,
  }) {
    return PianoStoreReadyState(
      instruments: instruments ?? this.instruments,
      instrument: instrument ?? this.instrument,
      loadingInstrument: identical(loadingInstrument, _unchanged)
          ? this.loadingInstrument
          : loadingInstrument as InstrumentEntity?,
      pressedNotes: pressedNotes ?? this.pressedNotes,
      pedalDown: pedalDown ?? this.pedalDown,
      controls: controls ?? this.controls,
      pitchBend: pitchBend ?? this.pitchBend,
      failure: identical(failure, _unchanged)
          ? this.failure
          : failure as Failure?,
    );
  }
}
