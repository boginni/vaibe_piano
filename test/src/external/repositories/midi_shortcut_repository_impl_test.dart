import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_shortcuts/midi_shortcut_enum.dart';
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
  test(
    'given a shortcut saved, and one this version does not know '
    'when they load '
    'then the known one comes back with its key',
    () async {
      final datasource = _FakeMidiShortcutsDatasource();
      final repository = MidiShortcutRepositoryImpl(datasource);

      await repository.save({MidiShortcutEnum.startOver: 21});
      datasource.saved = {...datasource.saved, 'somethingNew': 22};

      expect((await repository.load()).success, {
        MidiShortcutEnum.startOver: 21,
      });
    },
  );
}
