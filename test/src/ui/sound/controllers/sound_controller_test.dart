import 'package:vaibe_piano/src/domain/dto/entities/sound_presets/sound_preset_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_choice_entity.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_control_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/score_instrument_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_family_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_font_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/default_sound_settings_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/synth_channel_entity.dart';
import 'package:vaibe_piano/src/domain/failures/sound_font_failure.dart';
import 'package:vaibe_piano/src/external/datasources/built_in_sound_presets_datasource.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_choice_controller.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_chord_preview_controller.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_controller.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_store.dart';
import 'package:vaibe_piano/src/ui/sound_presets/controllers/sound_presets_controller.dart';
import 'package:vaibe_piano/src/ui/sound_presets/controllers/sound_presets_store.dart';

import '../../../fakes/fake_repositories.dart';

void main() {
  const input = SynthChannelEntity.input;
  const song = SynthChannelEntity.part('P1');
  const violin = ScoreInstrumentEntity(part: 'P1', name: 'Violin');
  const strings = SoundEntity(
    id: 'sf2:40',
    name: 'Violin',
    family: SoundFamilyEnum.strings,
  );
  const organ = SoundEntity(
    id: 'sf2:1',
    name: 'Organ',
    family: SoundFamilyEnum.organ,
  );

  const jeux = SoundFontEntity('/fonts/jeux14.sf2');
  const fluid = SoundFontEntity('/fonts/fluid_r3_gm.sf2');

  late FakeSoundRepository sound;
  late FakeSynthRepository synth;
  late SoundStore store;
  late FakeSoundChoiceRepository choices;
  late SoundController controller;

  late List<SoundPresetEntity> builtInPresets;

  setUpAll(() async {
    builtInPresets = await const BuiltInSoundPresetsDatasource().read();
  });

  setUp(() {
    sound = FakeSoundRepository();
    synth = FakeSynthRepository();
    store = SoundStore();
    controller = SoundController(
      sound,
      synth,
      store: store,
      soundPresetsController: SoundPresetsController(
        FakeSoundPresetRepository(),
        store: SoundPresetsStore(),
      ),
      soundChoiceController: SoundChoiceController(
        choices = FakeSoundChoiceRepository(),
        synth,
        store: store,
      ),
      chordPreviewController: SoundChordPreviewController(synth),
    );
  });

  Future<void> startWithLastUsedSoundFont() async {
    await controller.init();
    await controller.openLastUsedSoundFont();
  }

  SoundStoreSuccessState ready() => store.state as SoundStoreSuccessState;

  test(
    'given the audio starts '
    'when the piano initializes '
    'then the built-in sound plays, then the first of the SoundFont',
    () async {
      sound.lastUsedSoundFontHas(
        const Result.success([
          organ,
          SoundEntity.synthPiano,
        ]),
      );

      await startWithLastUsedSoundFont();

      expect(ready().channel(input).sound, organ);
      expect(ready().channels.keys, [input]);
      expect(sound.selectedOn, [
        (input, SoundEntity.synthPiano),
        (input, organ),
      ]);
    },
  );

  test('given the repository starts the player on another sound and channel '
      'when the piano initializes '
      'then the controller uses those', () async {
    sound.defaultSettings = const Result.success(
      DefaultSoundSettingsEntity(
        sounds: [strings, organ],
        playerSound: organ,
        playerChannel: song,
      ),
    );

    await controller.init();
    controller.performAsPlayer(const NoteOnEvent(60, 1));

    expect(ready().player.sound, organ);
    expect(synth.performedBy(song), [const NoteOnEvent(60, 1)]);
  });

  test('given a SoundFont whose default is not its first sound '
      'when it opens with no sound saved '
      'then the player gets its default', () async {
    sound.soundsOfSoundFont = const Result.success([strings, organ]);
    sound.defaultSound = organ;
    await controller.init();

    await controller.openSoundFont(fluid);

    expect(ready().player.sound, organ);
    expect(ready().openSoundFont, fluid);
  });

  test('given the starting sounds cannot be loaded '
      'when the piano initializes '
      'then the failure takes the place of the sounds', () async {
    sound.defaultSettings = const Result.failure(
      SoundFontFailure('unreachable', StackTrace.empty),
    );

    await expectLater(controller.init(), throwsA(isA<SoundFontFailure>()));

    expect(store.state, isA<SoundStoreFailureState>());
  });

  test('given the SoundFont cannot be read '
      'when the piano initializes '
      'then the synth piano plays and the failure is shown', () async {
    sound.lastUsedSoundFontHas(
      const Result.failure(
        SoundFontFailure('missing', StackTrace.empty),
      ),
    );

    await expectLater(
      startWithLastUsedSoundFont(),
      throwsA(isA<SoundFontFailure>()),
    );

    expect(ready().channel(input).sound, SoundEntity.synthPiano);
    expect(ready().failure, isA<SoundFontFailure>());
  });

  test(
    'given the synth piano ready '
    'when a SoundFont is picked and opened '
    'then its sounds replace the list, the player gets the first one and '
    'each instrument the one closest to it',
    () async {
      await startWithLastUsedSoundFont();
      await controller.setUpSongInstruments(const [violin]);
      sound.matches['Violin'] = strings;
      sound.picked = const Result.success(jeux);
      sound.lastUsedSoundFontHas(
        const Result.success([
          organ,
          SoundEntity.synthPiano,
        ]),
      );
      final picked = await controller.pickSoundFont(label: 'SoundFonts');
      await controller.openSoundFont(picked!);

      expect(sound.pickLabels, ['SoundFonts']);
      expect(ready().sounds, [organ, SoundEntity.synthPiano]);
      expect(ready().channel(input).sound, organ);
      expect(ready().channel(song).sound, strings);
      expect(synth.released, containsAll([input, song]));
    },
  );

  test('given SoundFonts used before '
      'when the sounds start '
      'then they are offered, the one in use first', () async {
    sound.soundFonts = [jeux, fluid];

    await startWithLastUsedSoundFont();

    expect(ready().soundFonts, [jeux, fluid]);
  });

  test('given SoundFonts used before '
      'when an earlier one is picked again '
      'then it is opened, its sounds listed and it moves first', () async {
    sound
      ..soundFonts = [jeux, fluid]
      ..inUse = jeux;
    await startWithLastUsedSoundFont();
    sound.soundsOfSoundFont = const Result.success([
      organ,
      SoundEntity.synthPiano,
    ]);

    await controller.openSoundFont(fluid);

    expect(sound.opened, [jeux, fluid]);
    expect(ready().soundFonts, [fluid, jeux]);
    expect(ready().sounds, [organ, SoundEntity.synthPiano]);
    expect(ready().channel(input).sound, organ);
  });

  test('given a SoundFont whose first sound is the one playing '
      'when another SoundFont is chosen '
      'then that sound is loaded again from it', () async {
    sound.lastUsedSoundFontHas(const Result.success([organ]));
    await startWithLastUsedSoundFont();

    await controller.openSoundFont(jeux);

    expect(sound.selected, [SoundEntity.synthPiano, organ, organ]);
    expect(ready().channel(input).loadingSound, isNull);
  });

  test('given a sound ready '
      'when choosing a SoundFont is cancelled '
      'then none is picked and nothing changes', () async {
    await startWithLastUsedSoundFont();

    expect(await controller.pickSoundFont(label: 'SoundFonts'), isNull);

    expect(ready().sounds, [SoundEntity.synthPiano]);
    expect(sound.selected, [SoundEntity.synthPiano]);
  });

  test('given a sound ready '
      'when picking a SoundFont fails '
      'then the sounds stay and the failure is shown', () async {
    await startWithLastUsedSoundFont();
    sound.picked = const Result.failure(
      SoundFontFailure('bad file', StackTrace.empty),
    );

    await expectLater(
      controller.pickSoundFont(label: 'SoundFonts'),
      throwsA(isA<SoundFontFailure>()),
    );

    expect(ready().sounds, [SoundEntity.synthPiano]);
    expect(ready().failure, isA<SoundFontFailure>());
  });

  test('given a sound ready '
      'when another sound is picked '
      'then what that channel sounds is let go and it plays the new one, '
      'while the other channel keeps its sound', () async {
    sound.lastUsedSoundFontHas(
      const Result.success([
        SoundEntity.synthPiano,
        organ,
      ]),
    );
    await startWithLastUsedSoundFont();
    await controller.setUpSongInstruments(const [violin]);
    controller.perform(input, const NoteOnEvent(60, 1));
    synth.released.clear();

    await controller.selectSound(input, organ);

    expect(synth.released, [input]);
    expect(sound.selectedOn.last, (input, organ));
    expect(ready().channel(input).sound, organ);
    expect(ready().channel(input).loadingSound, isNull);
    expect(ready().channel(song).sound, SoundEntity.synthPiano);
  });

  test('given an instrument of the song sounding '
      'when it is muted, then unmuted '
      'then it lets go and plays no note, then plays again', () async {
    await startWithLastUsedSoundFont();
    await controller.setUpSongInstruments(const [violin]);
    controller.perform(song, const NoteOnEvent(60, 1));
    synth.released.clear();

    controller.setMuted(song, isMuted: true);
    synth.performedOn.clear();
    controller
      ..perform(song, const NoteOnEvent(62, 1))
      ..perform(song, const NoteOffEvent(60));

    expect(synth.released, [song]);
    expect(synth.performedOn, [(song, const NoteOffEvent(60))]);
    expect(ready().channel(song).muted, isTrue);

    controller
      ..setMuted(song, isMuted: false)
      ..perform(song, const NoteOnEvent(64, 1));

    expect(synth.performedOn.last, (song, const NoteOnEvent(64, 1)));
  });

  test('given a muted instrument of the song '
      'when its preview is held, then let go '
      'then a C major chord sounds on it, then stops', () async {
    await startWithLastUsedSoundFont();
    await controller.setUpSongInstruments(const [violin]);
    controller.setMuted(song, isMuted: true);
    synth.performedOn.clear();

    controller.chordPreviewController.startPreview(song);
    expect(synth.performedOn.map((e) => e.$1).toSet(), {song});
    expect(
      synth.performedOn.map((e) => (e.$2 as NoteOnEvent).note),
      [60, 64, 67, 72],
    );

    synth.performedOn.clear();
    controller.chordPreviewController.stopPreview(song);
    expect(
      synth.performedOn.map((e) => (e.$2 as NoteOffEvent).note),
      [60, 64, 67, 72],
    );
  });

  test('given the sound is still loading '
      'when a note is performed '
      'then nothing plays', () {
    controller.perform(input, const NoteOnEvent(60, 1));

    expect(synth.performed, isEmpty);
  });

  test(
    'given the controls set for an organ '
    'when the clean piano preset is applied '
    'then every control of that channel goes back to where it starts, '
    'and the other channel keeps its own',
    () async {
      await startWithLastUsedSoundFont();
      await controller.setUpSongInstruments(const [violin]);
      controller
        ..setControl(input, SoundControlEnum.reverb, 1.7)
        ..setControl(input, SoundControlEnum.delay, 0.4)
        ..setControl(song, SoundControlEnum.reverb, 0.3);

      controller.applyPreset(input, builtInPresets.first);

      expect(controller.controls(input), {
        for (final control in SoundControlEnum.values) control: control.initial,
      });
      expect(controller.controls(song)[SoundControlEnum.reverb], 0.3);
      expect(
        synth.performedBy(song).whereType<ControlChangeEvent>(),
        hasLength(1),
      );
    },
  );

  test('given a song with a violin and a part no sound fits '
      'when its instruments are used '
      'then each gets a channel: the violin on the closest sound, the other '
      'on the sound the player has', () async {
    sound.lastUsedSoundFontHas(const Result.success([organ, strings]));
    sound.matches['Violin'] = strings;
    await startWithLastUsedSoundFont();

    await controller.setUpSongInstruments(const [
      violin,
      ScoreInstrumentEntity(part: 'P2', name: 'Part 2'),
    ]);

    expect(ready().channel(song).sound, strings);
    expect(ready().channel(song).instrument, violin);
    expect(
      ready().channel(const SynthChannelEntity.part('P2')).sound,
      organ,
    );
    expect(sound.selectedOn, [
      (input, SoundEntity.synthPiano),
      (input, organ),
      (song, strings),
      (const SynthChannelEntity.part('P2'), organ),
    ]);
  });

  test('given a song open with its instruments '
      'when another song opens, or it closes '
      'then instruments no longer there are let go and dropped, and one '
      'still there keeps its controls', () async {
    await startWithLastUsedSoundFont();
    await controller.setUpSongInstruments(const [violin]);
    controller.setControl(song, SoundControlEnum.reverb, 0.3);
    const flute = ScoreInstrumentEntity(part: 'P2', name: 'Flute');

    await controller.setUpSongInstruments(const [violin, flute]);
    expect(controller.controls(song)[SoundControlEnum.reverb], 0.3);
    expect(sound.dropped, isEmpty);

    await controller.setUpSongInstruments(const []);
    expect(
      sound.dropped,
      unorderedEquals([song, const SynthChannelEntity.part('P2')]),
    );
    expect(ready().channels.keys, [input]);
  });

  test(
    'given a violin with its own sound and reverb '
    'when the player matches it, and its sound then changes '
    'then the player gets its sound and controls, and follows the change',
    () async {
      sound.lastUsedSoundFontHas(const Result.success([organ, strings]));
      sound.matches['Violin'] = strings;
      await startWithLastUsedSoundFont();
      await controller.setUpSongInstruments(const [violin]);
      controller.setControl(song, SoundControlEnum.reverb, 0.6);

      await controller.matchPlayerToInstrument(song);
      expect(ready().channel(input).sound, strings);
      expect(controller.controls(input)[SoundControlEnum.reverb], 0.6);

      await controller.selectSound(song, organ);
      controller.setControl(song, SoundControlEnum.delay, 0.2);
      expect(ready().channel(input).sound, organ);
      expect(controller.controls(input)[SoundControlEnum.delay], 0.2);

      controller.stopMatchingInstrument();
      controller.setControl(song, SoundControlEnum.delay, 0.5);
      expect(controller.controls(input)[SoundControlEnum.delay], 0.2);
    },
  );

  test('given SoundFonts used before, none ticked '
      'when the sounds start '
      'then none is opened and only the synth piano is there', () async {
    sound.soundFonts = [jeux, fluid];

    await startWithLastUsedSoundFont();

    expect(sound.opened, isEmpty);
    expect(ready().openSoundFont, isNull);
    expect(ready().sounds, [SoundEntity.synthPiano]);
  });

  test('given a SoundFont open, its sounds on the player and an instrument '
      'when it is let go of '
      'then only the synth piano is left, on every channel', () async {
    sound.lastUsedSoundFontHas(
      const Result.success([organ, strings, SoundEntity.synthPiano]),
    );
    await startWithLastUsedSoundFont();
    await controller.setUpSongInstruments(const [violin]);
    sound.matches['Violin'] = strings;

    await controller.closeSoundFont();

    expect(sound.closedSoundFonts, 1);
    expect(sound.inUse, isNull);
    expect(ready().openSoundFont, isNull);
    expect(ready().soundFonts, isNotEmpty);
    expect(ready().sounds, [SoundEntity.synthPiano]);
    expect(ready().channel(input).sound, SoundEntity.synthPiano);
    expect(ready().channel(song).sound, SoundEntity.synthPiano);
  });

  test('given only the synth piano '
      'when the SoundFont is let go of '
      'then nothing happens', () async {
    await startWithLastUsedSoundFont();

    await controller.closeSoundFont();

    expect(sound.closedSoundFonts, 0);
  });

  group('given a sound and a preset left in the last run', () {
    setUp(() {
      sound.lastUsedSoundFontHas(
        const Result.success([
          SoundEntity.synthPiano,
          strings,
          organ,
        ]),
      );
      choices.kept = SoundChoiceEntity(
        soundId: organ.id,
        soundName: organ.name,
        controls: {
          for (final c in SoundControlEnum.values) c: c.initial,
          SoundControlEnum.reverb: 1.5,
        },
        preset: 'built_in:cathedralOrgan',
        matching: true,
      );
    });

    test('when the app starts '
        'then they are loaded again, as they were', () async {
      await startWithLastUsedSoundFont();

      final channel = ready().channel(input);
      expect(channel.sound, organ);
      expect(sound.selectedOn, [
        (input, SoundEntity.synthPiano),
        (input, organ),
      ]);
      expect(channel.controls[SoundControlEnum.reverb], 1.5);
      expect(channel.preset, 'built_in:cathedralOrgan');
      expect(store.matching, isTrue);
      expect(
        synth
            .performedBy(input)
            .whereType<ControlChangeEvent>()
            .where(
              (c) => c.control == SoundControlEnum.reverb && c.value == 1.5,
            ),
        hasLength(1),
      );
    });

    test('when the SoundFont no longer has that sound '
        'then the first one plays', () async {
      sound.lastUsedSoundFontHas(
        const Result.success([SoundEntity.synthPiano]),
      );

      await startWithLastUsedSoundFont();

      expect(ready().channel(input).sound, SoundEntity.synthPiano);
    });

    test('when the song of the last run opens with it '
        'then the instrument played takes the sound left, not its own '
        'default', () async {
      sound.matches['Violin'] = strings;
      await startWithLastUsedSoundFont();
      await controller.setUpSongInstruments([violin]);

      await controller.matchInstrumentToPlayer(song);

      expect(ready().channel(input).sound, organ);
      expect(ready().channel(song).sound, organ);
      expect(ready().channel(song).controls[SoundControlEnum.reverb], 1.5);
    });
  });

  test('given the player changes their sound '
      'when an instrument, a preset and a knob are chosen '
      'then each is kept for the next run', () async {
    sound.lastUsedSoundFontHas(
      const Result.success([SoundEntity.synthPiano, organ]),
    );
    await startWithLastUsedSoundFont();

    await controller.selectSound(input, organ);
    final preset = builtInPresets[3];
    controller.applyPreset(input, preset);

    expect(choices.kept!.soundId, organ.id);
    expect(choices.kept!.preset, preset.id);
    expect(preset.matches(choices.kept!.controls), isTrue);

    controller.setControl(input, SoundControlEnum.reverb, 0.2);

    expect(choices.kept!.preset, preset.id);
    expect(preset.matches(choices.kept!.controls), isFalse);
  });

  test('given controls changed since their preset '
      'when they are saved under a name '
      'then that is the preset they are based on', () async {
    await startWithLastUsedSoundFont();
    controller
      ..applyPreset(input, builtInPresets.first)
      ..setControl(input, SoundControlEnum.reverb, 0.2);
    final presets = controller.soundPresetsController.store;
    presets.name.text = 'Mine';

    await controller.savePreset(input);

    final id = ready().channel(input).preset;
    expect(id, 'saved:Mine');
    expect(
      presets.presets
          .singleWhere((p) => p.id == id)
          .matches(ready().channel(input).controls),
      isTrue,
    );
  });

  test('given the player left on a sound of the SoundFont '
      'when it starts without it, then loads it '
      'then the synth piano plays at first, and that sound comes back, never '
      'forgotten', () async {
    sound
      ..soundsOfSoundFont = const Result.success([
        organ,
        strings,
        SoundEntity.synthPiano,
      ])
      ..soundFonts = [fluid];
    choices.kept = SoundChoiceEntity(
      soundId: strings.id,
      soundName: strings.name,
      controls: const {},
    );

    await controller.init();
    expect(ready().channel(input).sound, SoundEntity.synthPiano);
    expect(ready().openSoundFont, isNull);
    expect(ready().soundFonts, [fluid]);
    controller.setControl(input, SoundControlEnum.reverb, 0.4);
    expect(choices.kept!.soundName, strings.name);

    await controller.openSoundFont(fluid);
    expect(ready().openSoundFont, fluid);
    expect(ready().channel(input).sound, strings);
  });
}
