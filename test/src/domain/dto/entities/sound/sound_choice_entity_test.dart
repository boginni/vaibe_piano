import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_choice_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_family_enum.dart';

void main() {
  SoundEntity sound(String id, String name) =>
      SoundEntity(id: id, name: name, family: SoundFamilyEnum.organ);
  const choice = SoundChoiceEntity(
    soundId: 'sf2:2',
    soundName: 'Flute 8',
    controls: {},
  );

  test('given two presets of the same name '
      'when the choice is looked for '
      'then the one at its place is found', () {
    expect(
      choice.findIn([sound('sf2:1', 'Flute 8'), sound('sf2:2', 'Flute 8')])?.id,
      'sf2:2',
    );
  });

  test('given another SoundFont '
      'when the choice is looked for '
      'then it is found by name, never by place alone', () {
    expect(
      choice.findIn([sound('sf2:2', 'Piano'), sound('sf2:9', 'Flute 8')])?.id,
      'sf2:9',
    );
    expect(choice.findIn([sound('sf2:2', 'Piano')]), isNull);
  });
}
