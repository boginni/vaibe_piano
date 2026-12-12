import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/splash/day_part_enum.dart';
import 'package:vaibe_piano/src/domain/failures/audio_engine_failure.dart';
import 'package:vaibe_piano/src/ui/settings/controllers/settings_controller.dart';
import 'package:vaibe_piano/src/ui/settings/controllers/settings_store.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_controller.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_store.dart';
import 'package:vaibe_piano/src/ui/sound_presets/controllers/sound_presets_controller.dart';
import 'package:vaibe_piano/src/ui/sound_presets/controllers/sound_presets_store.dart';
import 'package:vaibe_piano/src/ui/splash/controllers/splash_controller.dart';
import 'package:vaibe_piano/src/ui/splash/controllers/splash_store.dart';

import '../../../fakes/fake_repositories.dart';

void main() {
  late FakeSoundRepository sounds;
  late SoundStore soundStore;
  late SettingsStore settingsStore;
  late SplashStore store;
  late SplashController controller;

  setUp(() {
    sounds = FakeSoundRepository();
    controller = SplashController(
      store: store = SplashStore(),
      shortest: Duration.zero,
      settingsController: SettingsController(
        FakeSettingsRepository(),
        store: settingsStore = SettingsStore(),
      ),
      soundController: SoundController(
        sounds,
        FakeSynthRepository(),
        FakeSoundChoiceRepository(),
        store: soundStore = SoundStore(),
        soundPresetsController: SoundPresetsController(
          FakeSoundPresetRepository(),
          store: SoundPresetsStore(),
        ),
      ),
    );
  });

  test('given the hours of a day '
      'when greeted '
      'then each has its part of the day', () {
    DayPartEnum at(int hour) => DayPartEnum.at(DateTime(2026, 12, 12, hour));

    expect([at(5), at(11)], everyElement(DayPartEnum.morning));
    expect([at(12), at(17)], everyElement(DayPartEnum.afternoon));
    expect([at(18), at(23), at(0), at(4)], everyElement(DayPartEnum.evening));
  });

  test('given the app starting '
      'when the splash ends '
      'then it greeted, and the sound and the settings are ready', () async {
    await controller.init();

    expect(store.dayPart, isNotNull);
    expect(soundStore.state, isA<SoundStoreReadyState>());
    expect(settingsStore.state, isA<SettingsStoreSuccessState>());
  });

  test('given audio that does not start '
      'when the splash ends '
      'then the failure is kept for the shell to tell', () async {
    sounds.started = Result.failure(
      AudioEngineFailure(StateError('no audio'), StackTrace.empty),
    );

    await expectLater(controller.init(), throwsA(anything));

    expect(soundStore.state, isA<SoundStoreFailureState>());
    expect(settingsStore.state, isA<SettingsStoreSuccessState>());
  });
}
