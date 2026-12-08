import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/heard_pitch_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/microphone_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/pitch_detection_method_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/pitch_settings_entity.dart';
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

  test('given the microphone listening with a pitch handler '
      'when it hears a pitch, then silence '
      'then the handler gets the pitch only', () async {
    final heard = <HeardPitchEntity>[];
    await controller.start(onEvent: (_) {}, onPitch: heard.add);

    repository.onPitch!(
      const HeardPitchEntity(frequency: 442, note: 69, cents: 7.9),
    );
    repository.onPitch!(null);

    expect(heard.single.note, 69);
  });

  test(
    'given pitch settings kept from the last run '
    'when restored then the store shows them and the repository uses them',
    () async {
      const kept = PitchSettingsEntity(
        method: PitchDetectionMethodEnum.autocorrelation,
        median: 5,
      );
      repository.saved = const Result.success(kept);

      await controller.restore();

      expect(store.pitchSettings, kept);
      expect(repository.used, kept);
    },
  );

  test('given the pitch settings '
      'when one is changed then it is used at once and kept', () async {
    final changed = const PitchSettingsEntity().copyWith(maxJumpCents: 0);

    await controller.setPitchSettings(changed);

    expect(store.pitchSettings, changed);
    expect(repository.used, changed);
    expect(repository.kept, changed);
  });
}
