import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_control_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound_presets/built_in_sound_preset_enum.dart';
import 'package:vaibe_piano/src/ui/sound_presets/controllers/sound_presets_controller.dart';
import 'package:vaibe_piano/src/ui/sound_presets/controllers/sound_presets_store.dart';

import '../../../fakes/fake_repositories.dart';

void main() {
  late FakeSoundPresetRepository repository;
  late SoundPresetsStore store;
  late SoundPresetsController controller;
  const controls = {SoundControlEnum.reverb: 0.5};

  setUp(() {
    repository = FakeSoundPresetRepository();
    store = SoundPresetsStore();
    controller = SoundPresetsController(repository, store: store);
  });

  tearDown(() => store.dispose());

  test(
    'given a name typed with spaces around it '
    'when the controls are saved '
    'then they are saved under the trimmed name and listed',
    () async {
      controller.startNaming();
      store.name.text = '  Warm  ';

      await controller.save(controls);

      expect(repository.saved, {'Warm': controls});
      expect(store.presets.map((preset) => preset.name), contains('Warm'));
    },
  );

  test(
    'given a blank name '
    'when the controls are saved '
    'then nothing is saved',
    () async {
      store.name.text = '   ';

      await controller.save(controls);

      expect(repository.saved, isEmpty);
    },
  );

  test(
    'given a name left from the last save '
    'when naming starts again '
    'then the field is empty',
    () {
      store.name.text = 'Warm';

      controller.startNaming();

      expect(store.name.text, isEmpty);
    },
  );

  test('given the built-in cathedral organ '
      'when the current settings are saved into it, then it is restored '
      'then it is listed as edited with them, then as it was', () async {
    await controller.init();
    final organ = store.presets.firstWhere(
      (p) => p.builtIn == BuiltInSoundPresetEnum.cathedralOrgan,
    );

    await controller.overwrite(organ, controls);
    final edited = store.presets.firstWhere((p) => p.id == organ.id);
    expect((edited.edited, edited.controls), (true, controls));

    await controller.restore(BuiltInSoundPresetEnum.cathedralOrgan);
    final restored = store.presets.firstWhere((p) => p.id == organ.id);
    expect(restored.edited, isFalse);
    expect(restored.controls, organ.controls);
  });

  test('given a preset of yours '
      'when the current settings are saved into it '
      'then it keeps its name with the new settings', () async {
    repository.saved['Warm'] = {SoundControlEnum.reverb: 0.1};
    await controller.init();

    await controller.overwrite(
      store.presets.firstWhere((p) => p.name == 'Warm'),
      controls,
    );

    expect(repository.saved, {'Warm': controls});
  });

  test('given presets used one after another '
      'when the presets are listed '
      'then the latest used come first', () async {
    repository.saved['Warm'] = controls;
    await controller.init();
    final warm = store.presets.firstWhere((p) => p.name == 'Warm');
    final organ = store.presets.firstWhere(
      (p) => p.builtIn == BuiltInSoundPresetEnum.baroqueOrgan,
    );

    await controller.used(organ);
    await controller.used(warm);

    expect(store.recent.map((p) => p.id), [warm.id, organ.id]);
  });
}
