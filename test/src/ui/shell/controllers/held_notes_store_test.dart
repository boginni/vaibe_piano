import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_control_enum.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/held_notes_store.dart';

void main() {
  test('given nothing held '
      'when a chord is struck with the pedal and one note let go '
      'then the other note and the pedal stay held', () {
    final held = const HeldNotesStoreState.initial()
        .after(const NoteOn(60, 1))
        .after(const NoteOn(64, 1))
        .after(const SustainPedal(pressed: true))
        .after(const NoteOff(60));

    expect(held.notes, {64});
    expect(held.pedalDown, isTrue);
  });

  test('given a note held '
      'when it is struck again, or a control moves '
      'then the state is the same one, so nothing redraws', () {
    final held = const HeldNotesStoreState.initial().after(const NoteOn(60, 1));

    expect(held.after(const NoteOn(60, 0.5)), same(held));
    expect(
      held.after(const ControlChange(SoundControlEnum.reverb, 0.5)),
      same(held),
    );
    expect(held.after(const NoteOff(61)), same(held));
  });

  test('given a note the song holds '
      'when the player plays it too, then lets go '
      'then it is the player one, and goes with no part left', () {
    final song = const HeldNotesStoreState.initial().after(
      const NoteOn(60, 1),
      part: 'P1',
    );
    expect(song.parts, {60: 'P1'});

    final player = song.after(const NoteOn(60, 1));
    expect(player.parts, isEmpty);
    expect(player.notes, {60});

    final released = player.after(const NoteOff(60));
    expect(released.notes, isEmpty);
    expect(released.parts, isEmpty);
  });
}
