import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaibe_piano/src/external/datasources/built_in_sound_presets_datasource.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_control_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound_presets/built_in_sound_preset_enum.dart';
import 'package:vaibe_piano/src/external/datasources/sound_presets_datasource.dart';
import 'package:vaibe_piano/src/external/repositories/sound_preset_repository_impl.dart';

class _FakeSoundPresetsDatasource implements SoundPresetsDatasource {
  Map<String, dynamic> saved = {};

  @override
  SharedPreferencesAsync get preferences => throw UnimplementedError();

  @override
  Future<Map<String, dynamic>> read() async => saved;

  @override
  Future<void> write(Map<String, dynamic> presets) async => saved = presets;

  Map<String, dynamic> builtIn = {};
  List<String> recent = [];

  @override
  Future<Map<String, dynamic>> readBuiltIn() async => builtIn;

  @override
  Future<void> writeBuiltIn(Map<String, dynamic> presets) async =>
      builtIn = presets;

  @override
  Future<List<String>> readRecent() async => recent;

  @override
  Future<void> writeRecent(List<String> ids) async => recent = ids;
}

void main() {
  late SoundPresetRepositoryImpl repository;

  setUp(
    () => repository = SoundPresetRepositoryImpl(
      _FakeSoundPresetsDatasource(),
      const BuiltInSoundPresetsDatasource(),
    ),
  );

  test(
    'given nothing saved '
    'when the presets are listed '
    'then the built-in ones come, each setting every control',
    () async {
      final presets = (await repository.list()).success;

      expect([
        for (final p in presets) p.builtIn,
      ], BuiltInSoundPresetEnum.values);
      for (final preset in presets) {
        expect(preset.controls.keys, SoundControlEnum.values);
        for (final MapEntry(:key, :value) in preset.controls.entries) {
          expect(value, inInclusiveRange(0, key.max));
        }
      }
      expect(presets.first.controls[SoundControlEnum.reverb], 0);
    },
  );

  test(
    'given two presets saved, one saved again '
    'when the presets are listed '
    'then they follow the built-in ones by name, the latest setting kept',
    () async {
      await repository.save('Toccata', {SoundControlEnum.reverb: 1.2});
      await repository.save('Bach', {SoundControlEnum.reverb: 0.3});
      await repository.save('Toccata', {SoundControlEnum.reverb: 1.9});

      final saved = [
        for (final p in (await repository.list()).success)
          if (p.name != null) p,
      ];

      expect([for (final p in saved) p.name], ['Bach', 'Toccata']);
      expect(saved.last.controls[SoundControlEnum.reverb], 1.9);
      expect(saved.last.controls[SoundControlEnum.cutoff], 1);
    },
  );

  test(
    'given a saved preset '
    'when it is deleted '
    'then only the built-in ones are left',
    () async {
      await repository.save('Toccata', {SoundControlEnum.reverb: 1.2});

      await repository.delete('Toccata');

      expect(
        (await repository.list()).success,
        hasLength(BuiltInSoundPresetEnum.values.length),
      );
    },
  );

  test(
    'given a built-in preset edited '
    'when the presets are listed, then after it is restored '
    'then it comes with the edited settings, then the original ones',
    () async {
      await repository.editBuiltIn(BuiltInSoundPresetEnum.cathedralOrgan, {
        SoundControlEnum.reverb: 0.6,
      });

      final edited = (await repository.list()).success.firstWhere(
        (p) => p.builtIn == BuiltInSoundPresetEnum.cathedralOrgan,
      );
      expect(edited.edited, isTrue);
      expect(edited.controls[SoundControlEnum.reverb], 0.6);
      expect(edited.controls.keys, SoundControlEnum.values);

      await repository.restoreBuiltIn(BuiltInSoundPresetEnum.cathedralOrgan);

      final restored = (await repository.list()).success.firstWhere(
        (p) => p.builtIn == BuiltInSoundPresetEnum.cathedralOrgan,
      );
      expect(restored.edited, isFalse);
      expect(restored.controls[SoundControlEnum.reverb], 1);
    },
  );

  test('given five presets used, one of them twice '
      'when the recent ones are read '
      'then the four latest come, each once, latest first', () async {
    final presets = (await repository.list()).success;
    for (final i in [0, 1, 2, 3, 1, 4]) {
      await repository.used(presets[i]);
    }

    expect((await repository.recent()).success, [
      presets[4].id,
      presets[1].id,
      presets[3].id,
      presets[2].id,
    ]);
  });
}
