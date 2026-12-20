import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/shell/opened_file_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/shell/opened_file_kind_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/settings/settings_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_family_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/splash/day_part_enum.dart';
import 'package:vaibe_piano/src/domain/failures/audio_engine_failure.dart';
import 'package:vaibe_piano/src/ui/settings/controllers/settings_controller.dart';
import 'package:vaibe_piano/src/ui/settings/controllers/settings_store.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_choice_controller.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_chord_preview_controller.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_controller.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_store.dart';
import 'package:vaibe_piano/src/ui/sound_presets/controllers/sound_presets_controller.dart';
import 'package:vaibe_piano/src/ui/sound_presets/controllers/sound_presets_store.dart';
import 'package:vaibe_piano/src/ui/splash/controllers/splash_controller.dart';
import 'package:vaibe_piano/src/ui/splash/controllers/splash_store.dart';

import '../../../fakes/fake_repositories.dart';

void main() {
  late FakeSoundRepository sounds;
  late FakeLocalFilesRepository localFiles;
  late FakeOpenWithRepository openWith;
  late FakeSettingsRepository settings;
  late SoundStore soundStore;
  late SettingsStore settingsStore;
  late SplashStore store;
  late SplashController controller;

  setUp(() {
    sounds = FakeSoundRepository();
    controller = SplashController(
      localFiles = FakeLocalFilesRepository(),
      openWith = FakeOpenWithRepository(),
      store: store = SplashStore(),
      shortest: Duration.zero,
      settingsController: SettingsController(
        settings = FakeSettingsRepository(),
        store: settingsStore = SettingsStore(),
      ),
      soundController: SoundController(
        sounds,
        FakeSynthRepository(),
        store: soundStore = SoundStore(),
        soundPresetsController: SoundPresetsController(
          FakeSoundPresetRepository(),
          store: SoundPresetsStore(),
        ),
        soundChoiceController: SoundChoiceController(
          FakeSoundChoiceRepository(),
          FakeSynthRepository(),
          store: soundStore,
        ),
        chordPreviewController: SoundChordPreviewController(
          FakeSynthRepository(),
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
    expect(soundStore.state, isA<SoundStoreSuccessState>());
    expect(settingsStore.state, isA<SettingsStoreSuccessState>());
  });

  test('given audio that does not start '
      'when the splash ends '
      'then the failure is kept for the shell to tell', () async {
    sounds.defaultSettings = Result.failure(
      AudioEngineFailure(StateError('no audio'), StackTrace.empty),
    );

    await expectLater(controller.init(), throwsA(anything));

    expect(soundStore.state, isA<SoundStoreFailureState>());
    expect(settingsStore.state, isA<SettingsStoreSuccessState>());
  });

  test('given quick start, and a SoundFont with a sound of it kept '
      'when the splash ends '
      'then only the synth piano is there, the SoundFont unread', () async {
    settings.loaded = const Result.success(SettingsEntity(fastStart: true));
    sounds.lastUsedSoundFontHas(
      const Result.success([
        SoundEntity(
          id: 'sf2:0',
          name: 'Grand',
          family: SoundFamilyEnum.piano,
        ),
        SoundEntity.synthPiano,
      ]),
    );

    await controller.init();

    final state = soundStore.state as SoundStoreSuccessState;
    expect(state.sounds, [SoundEntity.synthPiano]);
    expect(state.openSoundFont, isNull);
    expect(localFiles.prepares, 1);
  });

  test(
    'given the app started to open a file, and a SoundFont with a sound '
    'of it kept '
    'when the splash ends '
    'then it starts quickly, as with quick start: the SoundFont unread',
    () async {
      openWith.launched = const Result.success(
        OpenedFileEntity(
          path: '/scores/minuet.mxl',
          kind: OpenedFileKindEnum.song,
        ),
      );
      sounds.lastUsedSoundFontHas(
        const Result.success([
          SoundEntity(
            id: 'sf2:0',
            name: 'Grand',
            family: SoundFamilyEnum.piano,
          ),
          SoundEntity.synthPiano,
        ]),
      );

      await controller.init();

      final state = soundStore.state as SoundStoreSuccessState;
      expect(state.sounds, [SoundEntity.synthPiano]);
      expect(state.openSoundFont, isNull);
    },
  );
}
