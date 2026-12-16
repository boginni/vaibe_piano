import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/note_hand_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_control_enum.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/held_notes_store.dart';

void main() {
  test('given nothing held '
      'when a chord is struck with the pedal and one note let go '
      'then the other note and the pedal stay held', () {
    final held = const HeldNotesStoreState.initial()
        .after(const NoteOnEvent(60, 1))
        .after(const NoteOnEvent(64, 1))
        .after(const SustainPedalEvent(pressed: true))
        .after(const NoteOffEvent(60));

    expect(held.notes, {64});
    expect(held.pedalDown, isTrue);
  });

  test('given a note held '
      'when it is struck again, or a control moves '
      'then the state is the same one, so nothing redraws', () {
    final held = const HeldNotesStoreState.initial().after(
      const NoteOnEvent(60, 1),
    );

    expect(held.after(const NoteOnEvent(60, 0.5)), same(held));
    expect(
      held.after(const ControlChangeEvent(SoundControlEnum.reverb, 0.5)),
      same(held),
    );
    expect(held.after(const NoteOffEvent(61)), same(held));
  });

  test('given a note the song holds '
      'when the player plays it too, then lets go '
      'then it is the player one, and goes with no part left', () {
    final song = const HeldNotesStoreState.initial().after(
      const NoteOnEvent(60, 1),
      part: 'P1',
    );
    expect(song.parts, {60: 'P1'});

    final player = song.after(const NoteOnEvent(60, 1));
    expect(player.parts, isEmpty);
    expect(player.notes, {60});

    final released = player.after(const NoteOffEvent(60));
    expect(released.notes, isEmpty);
    expect(released.parts, isEmpty);
  });

  test('given the song holding a left-hand note and a right-hand one '
      'when the left one is let go '
      'then only the right one keeps its hand, for its shade', () {
    final held = const HeldNotesStoreState.initial()
        .after(const NoteOnEvent(48, 1), part: 'P1', hand: NoteHandEnum.left)
        .after(const NoteOnEvent(60, 1), part: 'P1', hand: NoteHandEnum.right)
        .after(const NoteOffEvent(48));

    expect(held.hands, {60: NoteHandEnum.right});
    expect(
      held.after(const NoteOnEvent(60, 1), part: 'P1'),
      isNot(same(held)),
    );
  });
}
