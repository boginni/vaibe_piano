import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaibe_piano/src/domain/dto/entities/settings/note_naming_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/settings/settings_entity.dart';
import 'package:vaibe_piano/src/external/datasources/settings_datasource.dart';
import 'package:vaibe_piano/src/external/repositories/settings_repository_impl.dart';

class _FakeSettingsDatasource implements SettingsDatasource {
  Map<String, dynamic> saved = {};

  @override
  SharedPreferencesAsync get preferences => throw UnimplementedError();

  @override
  Future<Map<String, dynamic>> read() async => saved;

  @override
  Future<void> write(Map<String, dynamic> settings) async => saved = settings;
}

void main() {
  late _FakeSettingsDatasource datasource;
  late SettingsRepositoryImpl repository;

  setUp(() {
    datasource = _FakeSettingsDatasource();
    repository = SettingsRepositoryImpl(datasource);
  });

  test('given nothing saved, or a naming unknown '
      'when the settings load '
      'then notes are named by letter', () async {
    expect((await repository.load()).success, const SettingsEntity());
    datasource.saved = {'naming': 'roman'};
    expect(
      (await repository.load()).success.naming,
      NoteNamingEnum.letters,
    );
  });

  test('given do re mi saved '
      'when the settings load again '
      'then they come back as saved', () async {
    const settings = SettingsEntity(naming: NoteNamingEnum.solfege);

    await repository.save(settings);

    expect((await repository.load()).success, settings);
  });

  test('given the microphone left on '
      'when the settings load again '
      'then it is on', () async {
    await repository.save(const SettingsEntity(microphone: true));

    expect((await repository.load()).success.microphone, isTrue);
  });
}
