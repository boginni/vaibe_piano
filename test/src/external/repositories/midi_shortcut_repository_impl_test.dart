import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_shortcuts/midi_shortcut_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_shortcuts/midi_shortcuts_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_shortcuts/midi_trigger_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_shortcuts/sound_shortcut_entity.dart';
import 'package:vaibe_piano/src/external/datasources/midi_shortcuts_datasource.dart';
import 'package:vaibe_piano/src/external/repositories/midi_shortcut_repository_impl.dart';

class _FakeMidiShortcutsDatasource implements MidiShortcutsDatasource {
  Map<String, dynamic> saved = {};

  @override
  SharedPreferencesAsync get preferences => throw UnimplementedError();

  @override
  Future<Map<String, dynamic>> read() async => saved;

  @override
  Future<void> write(Map<String, dynamic> shortcuts) async => saved = shortcuts;
}

void main() {
  test('given hot keys of every kind saved '
      'when they load '
      'then they come back, sounds too', () async {
    final repository = MidiShortcutRepositoryImpl(
      _FakeMidiShortcutsDatasource(),
    );
    const actions = {
      MidiShortcutEnum.startOver: MidiTriggerEntity.note(21),
      MidiShortcutEnum.pause: MidiTriggerEntity.controller(67),
    };
    const organ = MidiTriggerEntity.program(19, bank: 131);

    await repository.save(
      const MidiShortcutsEntity(
        actions: actions,
        sounds: [
          SoundShortcutEntity(
            id: 4,
            trigger: organ,
            soundId: 'sf2:0:19',
            soundName: 'Church Organ',
            preset: 'built_in:cathedralOrgan',
          ),
          SoundShortcutEntity(id: 5),
        ],
      ),
    );
    final loaded = (await repository.load()).success;

    expect(loaded.actions, actions);
    expect(loaded.sounds.first.trigger, organ);
    expect(loaded.sounds.first.soundName, 'Church Organ');
    expect(loaded.sounds.first.preset, 'built_in:cathedralOrgan');
    expect(loaded.sounds.last.trigger, isNull);
  });

  test('given a start-over key saved before any input could be a hot key '
      'when it loads '
      'then it is still there, and what is not known is left out', () async {
    final datasource = _FakeMidiShortcutsDatasource()
      ..saved = {'startOver': 21, 'somethingNew': 22};

    final loaded = (await MidiShortcutRepositoryImpl(
      datasource,
    ).load()).success;

    expect(loaded.actions, {
      MidiShortcutEnum.startOver: const MidiTriggerEntity.note(21),
    });
  });
}
