import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_control_enum.dart';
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
}
