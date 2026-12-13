import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/external/stores/sound_choice_save_store.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_choice_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_control_enum.dart';
import 'package:vaibe_piano/src/external/datasources/sound_choice_datasource.dart';
import 'package:vaibe_piano/src/external/repositories/sound_choice_repository_impl.dart';

class _FakeSoundChoiceDatasource implements SoundChoiceDatasource {
  Map<String, dynamic>? saved;
  int writes = 0;

  @override
  Future<Map<String, dynamic>?> read() async => saved;

  @override
  Future<void> write(Map<String, dynamic> choice) async {
    writes++;
    saved = choice;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakeSoundChoiceDatasource datasource;
  late SoundChoiceRepositoryImpl repository;

  setUp(() {
    datasource = _FakeSoundChoiceDatasource();
    repository = SoundChoiceRepositoryImpl(
      datasource,
      store: SoundChoiceSaveStore(),
      settle: const Duration(milliseconds: 5),
    );
  });

  SoundChoiceEntity choice(double reverb) => SoundChoiceEntity(
    soundId: 'sf2:19',
    soundName: 'Church Organ',
    controls: {SoundControlEnum.reverb: reverb},
    preset: 'built_in:cathedralOrgan',
    matching: true,
  );

  test('given nothing kept '
      'when it is read '
      'then there is no choice', () async {
    expect((await repository.read()).success, isNull);
  });

  test('given a knob being turned '
      'when many choices come at once '
      'then only the last one is written, and is read back', () async {
    await Future.wait([
      for (var i = 0; i <= 10; i++) repository.save(choice(i / 10)),
    ]);

    expect(datasource.writes, 1);
    final read = (await repository.read()).success!;
    expect(read.soundId, 'sf2:19');
    expect(read.soundName, 'Church Organ');
    expect(read.controls[SoundControlEnum.reverb], 1);
    expect(read.controls[SoundControlEnum.volume], 0.5);
    expect(read.preset, 'built_in:cathedralOrgan');
    expect(read.matching, isTrue);
  });

  test('given a choice still waiting '
      'when the app quits '
      'then it is written at once, and only once', () async {
    final saving = repository.save(choice(0.5));
    await repository.flush();
    expect(datasource.writes, 1);

    await saving;
    expect(datasource.writes, 1);
  });
}
