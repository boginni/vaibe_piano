import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_character_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_control_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_family_enum.dart';

void main() {
  test(
    'given an organ, a piano and a drum kit '
    'when how they sustain is read '
    'then the organ holds, the piano dies away and the drums do not last',
    () {
      double sustainOf(SoundFamilyEnum family) =>
          SoundCharacterEntity(family: family).sustain;

      expect(sustainOf(SoundFamilyEnum.organ), 1);
      expect(sustainOf(SoundFamilyEnum.piano), 0.35);
      expect(sustainOf(SoundFamilyEnum.drumKits), 0);
    },
  );

  test(
    'given a piano with no reverb, then with the reverb up '
    'when how long it goes on after release is read '
    'then the room adds to it, within its bounds',
    () {
      const dry = SoundCharacterEntity(family: SoundFamilyEnum.piano);
      const wet = SoundCharacterEntity(
        family: SoundFamilyEnum.piano,
        controls: {SoundControlEnum.reverb: 2},
      );

      expect(dry.afterRelease, closeTo(0.525, 1e-9));
      expect(wet.afterRelease, closeTo(2.325, 1e-9));
      expect(
        const SoundCharacterEntity(
          family: SoundFamilyEnum.drumKits,
          controls: {SoundControlEnum.release: 0},
        ).afterRelease,
        0.25,
      );
    },
  );

  test(
    'given no controls '
    'when they are read '
    'then each is the control as a new sound has it',
    () {
      const plain = SoundCharacterEntity();

      expect(plain.brightness, 1);
      expect(plain.reverb, 0);
      expect(plain.wobble, 0);
    },
  );
}
