import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/midi_event.dart';

// The notes being played, by the player or the song, and the pedal: what the
// instrument view lights up, whether or not a sound plays them.
class HeldNotesStore extends ChangeNotifier
    implements ValueListenable<HeldNotesStoreState> {
  HeldNotesStoreState _state = const HeldNotesStoreState();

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

  final Set<int> notes;

  // The notes the song holds, by the part playing them; the player's are
  // not in it.
  final Map<int, String> parts;
  final bool pedalDown;

  // The same state when nothing it holds changes, so nothing redraws. `part`
  // is the song's instrument playing it; null for the player.
  HeldNotesStoreState after(MidiEvent event, {String? part}) => switch (event) {
    NoteOn(:final note) when notes.contains(note) && parts[note] == part =>
      this,
    NoteOn(:final note) => HeldNotesStoreState(
      notes: {...notes, note},
      parts: part == null ? ({...parts}..remove(note)) : {...parts, note: part},
      pedalDown: pedalDown,
    ),
    NoteOff(:final note) =>
      notes.contains(note)
          ? HeldNotesStoreState(
              notes: {...notes}..remove(note),
              parts: {...parts}..remove(note),
              pedalDown: pedalDown,
            )
          : this,
    SustainPedal(:final pressed) =>
      pressed == pedalDown
          ? this
          : HeldNotesStoreState(
              notes: notes,
              parts: parts,
              pedalDown: pressed,
            ),
    ControlChange() || PitchBend() => this,
  };
}
