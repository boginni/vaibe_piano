import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/heard_pitch_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/microphone_entity.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/microphone_input_controller.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/microphone_input_store.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/microphone_tuner_store.dart';

import '../../../fakes/fake_repositories.dart';

void main() {
  late FakeMicrophoneInputRepository repository;
  late MicrophoneInputStore store;
  late MicrophoneTunerStore tuner;
  late MicrophoneInputController controller;

  setUp(() {
    repository = FakeMicrophoneInputRepository();
    store = MicrophoneInputStore();
    tuner = MicrophoneTunerStore();
    controller = MicrophoneInputController(
      repository,
      store: store,
      tunerStore: tuner,
    );
  });

  test('given the microphone listening on the default '
      'when the USB one is picked '
      'then it listens again, from the USB one', () async {
    await controller.refresh();
    await controller.start(onEvent: (_) {});

    await controller.select(store.microphones.last, onEvent: (_) {});

    expect(store.microphones, hasLength(2));
    expect(repository.device, const MicrophoneEntity(id: 'usb', name: ''));
    expect(repository.stops, 1);
    expect(store.listening, isTrue);
  });

  test('given the microphone listening '
      'when it hears a pitch, then stops '
      'then the tuner shows it, then nothing', () async {
    await controller.start(onEvent: (_) {});

    repository.onPitch!(
      const HeardPitchEntity(frequency: 442, note: 69, cents: 7.9),
    );
    expect(tuner.pitch?.note, 69);

    await controller.stop();
    expect(tuner.pitch, isNull);
  });
}
