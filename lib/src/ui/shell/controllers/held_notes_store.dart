import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/play_along/note_hand_enum.dart';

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
    this.hands = const {},
    this.pedalDown = false,
  });

  const HeldNotesStoreState.initial() : this();

  final Set<int> notes;

  final Map<int, String> parts;

  /// The hand of each note the song holds, when it is one.
  final Map<int, NoteHandEnum> hands;
  final bool pedalDown;

  HeldNotesStoreState after(
    MidiEvent event, {
    String? part,
    NoteHandEnum hand = NoteHandEnum.either,
  }) => switch (event) {
    NoteOnEvent(:final note)
        when notes.contains(note) &&
            parts[note] == part &&
            (hands[note] ?? NoteHandEnum.either) == hand =>
      this,
    NoteOnEvent(:final note) => HeldNotesStoreState(
      notes: {...notes, note},
      parts: part == null ? ({...parts}..remove(note)) : {...parts, note: part},
      hands: part == null || hand == NoteHandEnum.either
          ? ({...hands}..remove(note))
          : {...hands, note: hand},
      pedalDown: pedalDown,
    ),
    NoteOffEvent(:final note) =>
      notes.contains(note)
          ? HeldNotesStoreState(
              notes: {...notes}..remove(note),
              parts: {...parts}..remove(note),
              hands: {...hands}..remove(note),
              pedalDown: pedalDown,
            )
          : this,
    SustainPedalEvent(:final pressed) =>
      pressed == pedalDown
          ? this
          : HeldNotesStoreState(
              notes: notes,
              parts: parts,
              hands: hands,
              pedalDown: pressed,
            ),
    ControlChangeEvent() ||
    PitchBendEvent() ||
    ControllerChangeEvent() ||
    ProgramChangeEvent() => this,
  };
}
