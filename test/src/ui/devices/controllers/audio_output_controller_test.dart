import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/audio_output_entity.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/audio_output_controller.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/audio_output_store.dart';

import '../../../fakes/fake_repositories.dart';

void main() {
  test('given speakers chosen on an earlier run '
      'when the outputs are listed and restored '
      'then the speakers are selected again', () async {
    final repository = FakeAudioOutputRepository()..saved = 'Speakers';
    final store = AudioOutputStore();
    final controller = AudioOutputController(repository, store: store);

    await controller.refresh();
    await controller.restore();

    expect(store.selected, const AudioOutputEntity(id: 1, name: 'Speakers'));
  });

  test('given an output chosen earlier that is gone '
      'when restored '
      'then the system default stays', () async {
    final repository = FakeAudioOutputRepository()..saved = 'Headphones';
    final store = AudioOutputStore();
    final controller = AudioOutputController(repository, store: store);

    await controller.refresh();
    await controller.restore();

    expect(store.selected, isNull);
    expect(repository.selected, isEmpty);
  });
}
