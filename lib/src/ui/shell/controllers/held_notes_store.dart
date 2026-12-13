import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/midi_event.dart';

class HeldNotesStore extends ChangeNotifier
    implements ValueListenable<HeldNotesStoreState> {
  HeldNotesStoreState _state = const HeldNotesStoreState.initial();

  HeldNotesStoreState get state => _state;

  set state(HeldNotesStoreState value) {
    if (identical(value, _state)) {
      return;
    }

    _state = value;
    notifyListeners();
  }

  @override
  HeldNotesStoreState get value => _state;
}

final class HeldNotesStoreState {
  const HeldNotesStoreState({
    this.notes = const {},
    this.parts = const {},
    this.pedalDown = false,
  });

  const HeldNotesStoreState.initial() : this();

  final Set<int> notes;

  final Map<int, String> parts;
  final bool pedalDown;

  HeldNotesStoreState after(MidiEvent event, {String? part}) => switch (event) {
    NoteOnEvent(:final note) when notes.contains(note) && parts[note] == part =>
      this,
    NoteOnEvent(:final note) => HeldNotesStoreState(
      notes: {...notes, note},
      parts: part == null ? ({...parts}..remove(note)) : {...parts, note: part},
      pedalDown: pedalDown,
    ),
    NoteOffEvent(:final note) =>
      notes.contains(note)
          ? HeldNotesStoreState(
              notes: {...notes}..remove(note),
              parts: {...parts}..remove(note),
              pedalDown: pedalDown,
            )
          : this,
    SustainPedalEvent(:final pressed) =>
      pressed == pedalDown
          ? this
          : HeldNotesStoreState(
              notes: notes,
              parts: parts,
              pedalDown: pressed,
            ),
    ControlChangeEvent() ||
    PitchBendEvent() ||
    ControllerChangeEvent() ||
    ProgramChangeEvent() => this,
  };
}
