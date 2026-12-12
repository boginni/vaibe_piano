import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/audio_output_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/audio_output_target_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/audio_outputs_entity.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/audio_output_controller.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/audio_output_store.dart';

import '../../../fakes/fake_repositories.dart';

void main() {
  const speakers = AudioOutputEntity(id: 1, name: 'Speakers');
  const headphones = AudioOutputEntity(id: 2, name: 'Headphones');
  late FakeAudioOutputRepository repository;
  late AudioOutputStore store;
  late AudioOutputController controller;

  setUp(() {
    repository = FakeAudioOutputRepository();
    store = AudioOutputStore();
    controller = AudioOutputController(repository, store: store);
  });

  test('given speakers chosen on an earlier run '
      'when the outputs are listed and restored '
      'then the speakers are used again', () async {
    repository.saved = const AudioOutputsEntity(everything: speakers);

    await controller.refresh();
    await controller.restore();

    expect(store.chosen.everything, speakers);
    expect(repository.used, hasLength(1));
  });

  test('given headphones chosen earlier that are gone '
      'when restored '
      'then the system default stays, and the choice is still kept', () async {
    repository.saved = const AudioOutputsEntity(everything: headphones);

    await controller.refresh();
    await controller.restore();

    expect(store.chosen, const AudioOutputsEntity());
    expect(repository.used, isEmpty);
    expect(repository.saved.everything, headphones);
  });

  test('given the metronome on the headphones '
      'when the speakers are chosen for everything '
      'then the metronome goes there too', () async {
    await controller.select(
      headphones,
      target: AudioOutputTargetEnum.metronome,
    );
    expect(store.chosen.of(AudioOutputTargetEnum.metronome), headphones);
    expect(store.chosen.of(AudioOutputTargetEnum.mySound), isNull);

    await controller.select(speakers);
    expect(store.chosen.of(AudioOutputTargetEnum.metronome), speakers);
    expect(store.chosen.of(AudioOutputTargetEnum.mySound), speakers);
    expect(repository.saved, store.chosen);
  });
}
