import '../../../fakes/fake_factories.dart';

import 'package:vaibe_piano/src/domain/dto/entities/app/tray_menu_entity.dart';

import 'dart:async';
import 'dart:ui' show FragmentProgram;

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:media_playback_components/media_playback_components.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/song_event_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/note_hand_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/play_along_hands_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/practice_mode_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/song_place_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_font_entity.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_font_preview_controller.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_font_preview_store.dart';
import 'package:vaibe_piano/src/domain/dto/entities/shell/opened_file_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/shell/opened_file_kind_enum.dart';
import 'package:vaibe_piano/src/ui/account/controllers/account_controller.dart';
import 'package:vaibe_piano/src/ui/levels/controllers/levels_controller.dart';
import 'package:vaibe_piano/src/ui/levels/controllers/levels_store.dart';
import 'package:vaibe_piano/src/ui/scoring/controllers/scoring_controller.dart';
import 'package:vaibe_piano/src/ui/scoring/controllers/scoring_store.dart';
import 'package:vaibe_piano/src/ui/account/controllers/account_store.dart';
import 'package:vaibe_piano/src/external/factories/sheet_writing_factory_impl.dart';
import 'package:vaibe_piano/src/ui/blank_sheet/controllers/blank_sheet_controller.dart';
import 'package:vaibe_piano/src/ui/blank_sheet/controllers/blank_sheet_cursor_store.dart';
import 'package:vaibe_piano/src/ui/blank_sheet/controllers/blank_sheet_store.dart';
import 'package:vaibe_piano/src/ui/instrument_view/piano/controllers/piano_store.dart';
import 'package:vaibe_piano/src/ui/instrument_view/violin/controllers/violin_store.dart';
import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/domain/dto/entities/shell/free_play_view_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/midi_device_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/domain/dto/entities/settings/note_naming_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_shortcuts/midi_shortcuts_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_shortcuts/sound_shortcut_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_shortcuts/midi_shortcut_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_shortcuts/midi_shortcut_slot_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_shortcuts/midi_trigger_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/play_along_note_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/play_along_step_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/shell/screen_layout_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/shell/screen_view_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_family_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/synth_channel_entity.dart';
import 'package:vaibe_piano/src/domain/failures/audio_engine_failure.dart';
import 'package:vaibe_piano/src/domain/failures/sound_font_failure.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/audio_output_controller.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/audio_output_store.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/microphone_input_controller.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/microphone_input_store.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/microphone_tuner_store.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/midi_input_controller.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/midi_input_store.dart';
import 'package:vaibe_piano/src/ui/metronome/controllers/metronome_controller.dart';
import 'package:vaibe_piano/src/ui/metronome/controllers/metronome_store.dart';
import 'package:vaibe_piano/src/domain/dto/entities/settings/note_effect_pace_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/settings/note_effect_style_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_control_enum.dart';
import 'package:vaibe_piano/src/ui/effects/controllers/note_effect_enum.dart';
import 'package:vaibe_piano/src/ui/effects/controllers/note_effects_controller.dart';
import 'package:vaibe_piano/src/ui/effects/controllers/note_effects_store.dart';
import 'package:vaibe_piano/src/ui/midi_shortcuts/controllers/midi_shortcuts_controller.dart';
import 'package:vaibe_piano/src/ui/midi_shortcuts/controllers/midi_shortcuts_store.dart';
import 'package:vaibe_piano/src/ui/practice/controllers/practice_controller.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_chord_preview_controller.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_controller.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/audio_output_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/audio_outputs_entity.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_cursor_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_recent_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_session_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_trace_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_view_store.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/held_notes_store.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/keys_held_store.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/note_trail_store.dart';
import 'package:vaibe_piano/src/ui/about/controllers/about_controller.dart';
import 'package:vaibe_piano/src/ui/about/controllers/about_store.dart';
import 'package:vaibe_piano/src/ui/local_files/controllers/local_files_controller.dart';
import 'package:vaibe_piano/src/ui/local_files/controllers/local_files_store.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/shell_controller.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/shell_store.dart';
import 'package:vaibe_piano/src/ui/settings/controllers/settings_controller.dart';
import 'package:vaibe_piano/src/ui/settings/controllers/settings_store.dart';
import 'package:vaibe_piano/src/domain/dto/entities/settings/settings_entity.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_choice_controller.dart';
import 'package:vaibe_piano/src/ui/sound_presets/controllers/sound_presets_controller.dart';
import 'package:vaibe_piano/src/ui/sound_presets/controllers/sound_presets_store.dart';

import 'package:vaibe_piano/src/domain/dto/entities/play_along/recent_song_entity.dart';

import '../../../fakes/fake_repositories.dart';
import '../../../fixtures/play_along_controller_fixture.dart';
import '../../../fixtures/shell_controller_fixture.dart';
import '../../../fixtures/song_fixture.dart';

void main() {
  const casio = MidiDeviceEntity(id: '40:0', name: 'CASIO');

  late FakeSoundRepository sound;
  late FakeSynthRepository synth;
  late FakeMidiInputRepository midi;
  late FakeMicrophoneInputRepository mic;
  late FakePlayAlongRepository playAlong;
  late FakePlayAlongNotesFactory notesFactory;
  late FakeMetronomeRepository metronome;
  late FakeMidiShortcutRepository shortcuts;
  late FakeScreenViewRepository views;
  late FakeSettingsRepository settingsRepository;
  late FakeAudioOutputRepository outputs;
  late SoundStore store;
  late NoteTrailStore trail;
  late HeldNotesStore heldNotes;
  late FakeSongRepository songs;
  late FakeSongPlaceRepository songPlaces;
  late FakeOpenWithRepository openWith;
  late FakeTrayRepository tray;
  late FakeSoundFontPreviewRepository soundFontPreview;
  late ShellController controller;

  setUp(() {
    sound = FakeSoundRepository();
    synth = FakeSynthRepository();
    midi = FakeMidiInputRepository();
    mic = FakeMicrophoneInputRepository();
    playAlong = FakePlayAlongRepository();
    metronome = FakeMetronomeRepository();
    shortcuts = FakeMidiShortcutRepository();
    views = FakeScreenViewRepository();
    settingsRepository = FakeSettingsRepository();
    store = SoundStore();
    heldNotes = HeldNotesStore();
    final soundController = SoundController(
      sound,
      synth,
      store: store,
      soundPresetsController: SoundPresetsController(
        FakeSoundPresetRepository(),
        store: SoundPresetsStore(),
      ),
      soundChoiceController: SoundChoiceController(
        FakeSoundChoiceRepository(),
        synth,
        store: store,
      ),
      chordPreviewController: SoundChordPreviewController(synth),
    );
    final playAlongController = playAlongControllerFixture(
      songs = FakeSongRepository()..song = Result.success(songFixture()),
      playAlong,
      notesFactory = FakePlayAlongNotesFactory(),
      FakeSelectionExportRepository(),
      FakeFingeringRepository(),
      songPlaces = FakeSongPlaceRepository(),
      FakeSessionExportRepository(),
      store: PlayAlongStore(),
      cursor: PlayAlongCursorStore(),
      viewStore: PlayAlongViewStore(),
      recentStore: PlayAlongRecentStore(),
      traces: PlayAlongTraceStore(),
      session: PlayAlongSessionStore(),
      scoreView: ScoreViewController(
        store: ScoreViewStore(),
        playback: ScorePlaybackStore(),
      ),
    );
    controller = shellControllerFixture(
      views,
      store: ShellStore(),
      heldNotesStore: heldNotes,
      keysHeldStore: KeysHeldStore(),
      noteEffectsController: NoteEffectsController(
        (_) => Completer<FragmentProgram>().future,
        store: NoteEffectsStore(),
      ),
      openWith: openWith = FakeOpenWithRepository(),
      tray: tray = FakeTrayRepository(),
      soundFontPreviewController: SoundFontPreviewController(
        soundFontPreview = FakeSoundFontPreviewRepository(),
        synth,
        store: SoundFontPreviewStore(),
      ),
      previewPlayer: MediaPlayerController(
        store: MediaPlayerStore(),
        engines: const [],
      ),
      blankSheetController: BlankSheetController(
        const SheetWritingFactoryImpl(),
        FakeSessionExportRepository(),
        store: BlankSheetStore(),
        cursor: BlankSheetCursorStore(),
        scoreView: ScoreViewController(
          store: ScoreViewStore(),
          playback: ScorePlaybackStore(),
        ),
      ),
      noteTrailStore: trail = NoteTrailStore(),
      pianoStore: PianoStore(),
      violinStore: ViolinStore(),
      soundController: soundController,
      microphoneInputController: MicrophoneInputController(
        mic,
        store: MicrophoneInputStore(),
        tunerStore: MicrophoneTunerStore(),
      ),
      midiInputController: MidiInputController(midi, store: MidiInputStore()),
      audioOutputController: AudioOutputController(
        outputs = FakeAudioOutputRepository(),
        store: AudioOutputStore(),
      ),
      metronomeController: MetronomeController(
        metronome,
        store: MetronomeStore(),
      ),
      midiShortcutsController: MidiShortcutsController(
        shortcuts,
        store: MidiShortcutsStore(),
      ),
      playAlongController: playAlongController,
      practiceController: PracticeController(
        soundController: soundController,
        playAlongController: playAlongController,
      ),
      levelsController: LevelsController(
        FakeLevelRepository(),
        store: LevelsStore(),
      ),
      scoringController: ScoringController(
        FakeScoreAttemptRepository(),
        store: ScoringStore(),
      ),
      localFilesController: LocalFilesController(
        FakeLocalFilesRepository(),
        FakeFileManagerRepository(),
        store: LocalFilesStore(),
      ),
      aboutController: AboutController(
        FakeAppInfoRepository(),
        store: AboutStore(),
      ),
      accountController: AccountController(
        FakeAccountRepository(),
        store: AccountStore(),
      ),
      settingsController: SettingsController(
        settingsRepository,
        store: SettingsStore(),
      ),
    );
  });

  const trayMenu = TrayMenuEntity(
    tooltip: 'Vaibe Piano',
    open: 'Open Vaibe Piano',
    quit: 'Quit Vaibe Piano',
  );

  Future<void> init() => controller.init(
    letterNames: const ['C', 'D', 'E', 'F', 'G', 'A', 'B'],
    solfegeNames: const ['Do', 'Re', 'Mi', 'Fa', 'Sol', 'La', 'Si'],
    trayMenu: trayMenu,
  );

  group('keep open', () {
    test('given it was kept on '
        'when the app starts '
        'then the tray icon goes up', () async {
      settingsRepository.loaded = const Result.success(
        SettingsEntity(keepOpen: true),
      );

      await init();
      await pumpEventQueue();

      expect(tray.kept.single.open, 'Open Vaibe Piano');
    });

    test(
      'given it was off '
      'when the app starts, then it is switched on and off '
      'then the icon goes up only once switched on, and down again',
      () async {
        await init();
        await pumpEventQueue();
        expect(tray.kept, isEmpty);

        await controller.setKeepOpen(true, trayMenu: trayMenu);
        expect(tray.kept, hasLength(1));
        expect(settingsRepository.saved.last.keepOpen, isTrue);

        await controller.setKeepOpen(false, trayMenu: trayMenu);
        expect(tray.stops, 1);
        expect(settingsRepository.saved.last.keepOpen, isFalse);
      },
    );
  });

  SoundStoreSuccessState ready() => store.state as SoundStoreSuccessState;

  HeldNotesStoreState held() => heldNotes.state;

  test(
    'given the audio starts and a saved layout '
    'when practice initializes '
    'then the MIDI input is watched, the outputs listed and the layout shown',
    () async {
      views.loaded = const Result.success(
        ScreenViewEntity(layout: ScreenLayoutEnum.song),
      );

      await init();

      expect(
        ready().channel(SynthChannelEntity.input).sound,
        SoundEntity.synthPiano,
      );
      expect(midi.isWatched, isTrue);
      final outputs = controller.audioOutputController.store;
      expect((outputs.listed, outputs.failure), (true, null));
      expect(controller.store.view.layout, ScreenLayoutEnum.song);
    },
  );

  test(
    'given the SoundFont cannot be read '
    'when practice initializes '
    'then the MIDI keyboard still plays the synth piano',
    () async {
      sound.lastUsedSoundFontHas(
        const Result.failure(
          SoundFontFailure('missing', StackTrace.empty),
        ),
      );

      await expectLater(init(), throwsA(isA<SoundFontFailure>()));
      midi.send(const NoteOnEvent(60, 1));

      expect(held().notes, {60});
    },
  );

  test(
    'given the audio cannot start '
    'when a MIDI key is played '
    'then nothing sounds, but it lights up and the play-along hears it',
    () async {
      sound.defaultSettings = const Result.failure(
        AudioEngineFailure('no device', StackTrace.empty),
      );
      await expectLater(init(), throwsA(isA<AudioEngineFailure>()));

      midi.send(const NoteOnEvent(60, 1));

      expect(synth.performed, isEmpty);
      expect(held().notes, {60});
      expect(playAlong.played, [60]);
    },
  );

  test(
    'given the song above the instrument '
    'when only the instrument is chosen '
    'then it shows and is saved',
    () async {
      await init();

      await controller.layoutController.setLayout(ScreenLayoutEnum.instrument);

      expect(controller.store.view.layout, ScreenLayoutEnum.instrument);
      expect(views.saved.single.layout, ScreenLayoutEnum.instrument);
    },
  );

  test('given a sound ready '
      'when a MIDI key is played '
      'then it sounds and shows as pressed', () async {
    await init();

    midi.send(const NoteOnEvent(60, 1));

    expect(synth.performed.single, isA<NoteOnEvent>());
    expect(held().notes, {60});
  });

  test('given keys held on a MIDI keyboard '
      'when the keyboard goes away '
      'then every note is released', () async {
    await init();
    await midi.connect(casio);
    midi.send(const NoteOnEvent(60, 1));
    midi.send(const SustainPedalEvent(pressed: true));

    await midi.disconnect();

    expect(synth.releases, 1);
    expect(held().notes, isEmpty);
    expect(held().pedalDown, isFalse);
  });

  test(
    'given a sound ready '
    'when notes are struck and released '
    'then only the strikes reach the play-along, after the sound',
    () async {
      await init();

      controller.pressKey(60);
      controller.releaseKey(60);
      controller.play(const NoteOnEvent(64, 0.5));

      expect(playAlong.played, [60, 64]);
      expect(synth.performedBy(SynthChannelEntity.input), hasLength(3));
    },
  );

  test(
    'given a song being listened to '
    'when its notes come and the song is closed '
    'then they sound through the synth, light up, and are let go',
    () async {
      notesFactory.notes = const [
        PlayAlongNoteEntity(part: 'P1', note: 60, start: 0, end: 8),
      ];
      await init();
      await controller.playAlongController.load('/songs/sheet.json');

      unawaited(controller.songController.toggleListening());
      controller.songController.advance(const Duration(milliseconds: 100));

      expect((synth.performed.last as NoteOnEvent).note, 60);
      expect(synth.performedOn.last.$1, const SynthChannelEntity.part('P1'));
      expect(held().notes, {60});
      expect(held().parts, {60: 'P1'});

      controller.songController.closeSong();

      expect((synth.performed.last as NoteOffEvent).note, 60);
      expect(held().notes, isEmpty);
    },
  );

  test(
    'given a song with drums, its piano hidden from the song view '
    'when it is listened to '
    'then both sound, but neither lights a key nor starts an effect',
    () async {
      notesFactory.notes = const [
        PlayAlongNoteEntity(part: 'piano', note: 60, start: 0, end: 8),
        PlayAlongNoteEntity(
          part: 'drums',
          note: 36,
          start: 0,
          end: 8,
          percussion: true,
        ),
      ];
      await init();
      await controller.playAlongController.load('/songs/sheet.json');
      controller.playAlongController.viewController.showPart(
        'piano',
        isShown: false,
      );

      unawaited(controller.songController.toggleListening());
      controller.songController.advance(const Duration(milliseconds: 100));

      expect(
        {
          for (final event in synth.performed.whereType<NoteOnEvent>())
            event.note,
        },
        {60, 36},
      );
      expect(held().notes, isEmpty);
      expect(controller.noteEffectsController.store.effects, isEmpty);
    },
  );

  test(
    'given the fire effect picked and the reverb up on your sound '
    'when you play a note '
    'then it burns, lasting as long as that sound rings on, and is kept',
    () async {
      await init();
      controller.soundController.setControl(
        SynthChannelEntity.input,
        SoundControlEnum.reverb,
        1,
      );

      await controller.setEffectStyle(NoteEffectStyleEnum.fire);
      controller.play(const NoteOnEvent(60, 0.8));

      final effect = controller.noteEffectsController.store.effects.single;

      expect(effect.effect, NoteEffectEnum.fire);
      expect(effect.sound.reverb, 1);
      expect(effect.sound.afterRelease, greaterThan(1));
      expect(
        settingsRepository.saved.last.effectStyle,
        NoteEffectStyleEnum.fire,
      );
    },
  );

  test(
    'given a song playing a note in its left hand '
    'when it sounds '
    'then the key and the effect both know that hand',
    () async {
      await init();

      controller.performanceController.performAll(const [
        SongEventEntity('P1', NoteOnEvent(48, 1), hand: NoteHandEnum.left),
      ]);

      expect(
        controller.noteEffectsController.store.effects.single.hand,
        NoteHandEnum.left,
      );
      expect(
        controller.performanceController.heldNotesStore.state.hands,
        {48: NoteHandEnum.left},
      );
    },
  );

  test(
    'given the effects set to move by pitch '
    'when it is picked '
    'then the effects move so and it is kept',
    () async {
      await init();

      await controller.setEffectPace(NoteEffectPaceEnum.pitch);

      expect(
        controller.noteEffectsController.store.pace,
        NoteEffectPaceEnum.pitch,
      );
      expect(
        settingsRepository.saved.last.effectPace,
        NoteEffectPaceEnum.pitch,
      );
    },
  );

  test(
    'given a song left live, with its drums switched off '
    'when it is opened again '
    'then it is live again and the drums are still off',
    () async {
      songPlaces.places['/songs/sheet.json'] = const SongPlaceEntity(
        quarters: 0,
        loopStart: null,
        loopEnd: null,
        parts: {'piano'},
        hands: PlayAlongHandsEnum.both,
        speed: 1,
        noteNames: false,
        zoom: 1,
        mode: PracticeModeEnum.live,
        mutedParts: {'drums'},
      );
      await init();
      await controller.songController.openRecentSong('/songs/sheet.json');

      final view = controller.playAlongController.viewStore.state;

      expect(view.mode, PracticeModeEnum.live);
      expect(view.mutedParts, {'drums'});
      expect(
        ready().channels[const SynthChannelEntity.part('drums')]!.muted,
        isTrue,
      );
    },
  );

  test(
    'given a song open '
    'when one of its instruments is switched off in playback, then on '
    'then the song view leaves it out, then has it back',
    () async {
      await init();
      await controller.songController.openRecentSong('/songs/sheet.json');
      final view = controller.playAlongController.viewStore;
      final part = switch (controller.soundController.store.state) {
        SoundStoreSuccessState(:final channels) => channels.keys.firstWhere(
          (channel) => channel.part != null,
        ),
        _ => throw StateError('No sound'),
      };

      controller.songController.setMuted(part, isMuted: true);
      expect(view.state.hiddenOnSheet, {part.part});

      controller.songController.setMuted(part, isMuted: false);
      expect(view.state.hiddenOnSheet, isEmpty);
    },
  );

  test(
    'given a 120 BPM song in 4/4 and the metronome synced '
    'when it plays at half speed '
    'then it shows 60 BPM and clicks each beat the cursor passes',
    () async {
      await init();
      await controller.songController.openRecentSong('/songs/sheet.json');
      controller.songController.setSpeed(0.5);
      controller.metronomeController.setSync(true);

      final settings = controller.metronomeController.store.heard;
      expect((settings.bpm, settings.beatsPerBar), (60, 4));
      expect(metronome.running, isFalse);

      controller.playAlongController.playbackController.listen();
      for (var t = 0; t < 2600; t += 10) {
        controller.songController.advance(const Duration(milliseconds: 10));
      }

      expect(metronome.beats, [0, 1, 2]);
    },
  );

  test(
    'given the metronome set to 90 by hand and synced with a song '
    'when the song is closed, or the sync turned off '
    'then it is at 90 again, and stopped',
    () async {
      await init();
      final store = controller.metronomeController.store;
      controller.metronomeController
        ..setBpm(90)
        ..setSync(true);
      await controller.songController.openRecentSong('/songs/sheet.json');
      expect((store.heard.bpm, store.on), (120, true));

      controller.songController.closeSong();
      expect((store.heard.bpm, store.on), (90, false));

      await controller.songController.openRecentSong('/songs/sheet.json');
      controller.metronomeController.toggleRunning();
      expect((store.heard.bpm, store.on), (90, false));
    },
  );

  test(
    'given a count-in of three '
    'when playback is asked for '
    'then the song holds still, and plays once it is counted',
    () async {
      await init();
      await controller.songController.openRecentSong('/songs/sheet.json');
      controller.metronomeController.setCountIn(3);
      bool listening() =>
          (controller.playAlongController.store.state
                  as PlayAlongStoreSuccessState)
              .listening;

      final starting = controller.songController.toggleListening();
      expect(metronome.counted?.bpm, 120);
      expect(controller.metronomeController.store.countingIn, 3);
      controller.play(const NoteOnEvent(60, 1));
      expect(listening(), isFalse);

      metronome.counting!.complete(true);
      await starting;
      expect(listening(), isTrue);
      expect(controller.metronomeController.store.countingIn, isNull);
    },
  );

  test(
    'given a count-in under way '
    'when playback is asked for again '
    'then it stops and the song does not start',
    () async {
      await init();
      await controller.songController.openRecentSong('/songs/sheet.json');
      controller.metronomeController.setCountIn(3);

      final starting = controller.songController.toggleListening();
      await controller.songController.toggleListening();
      await starting;

      expect(
        (controller.playAlongController.store.state
                as PlayAlongStoreSuccessState)
            .listening,
        isFalse,
      );
      expect(controller.metronomeController.store.countingIn, isNull);
    },
  );

  test(
    'given the song started over with a count-in '
    'when you play before its last beat, then on it '
    'then the song takes only the second, which ends the count',
    () async {
      await init();
      await controller.songController.openRecentSong('/songs/sheet.json');
      controller.metronomeController.setCountIn(3);

      final starting = controller.songController.startOver();
      controller.play(const NoteOnEvent(60, 1));
      expect(playAlong.played, isEmpty);
      expect(synth.performed, hasLength(1));
      expect(controller.metronomeController.store.countingIn, 3);

      controller.metronomeController.store.countingIn = 1;
      controller.play(const NoteOnEvent(62, 1));
      await starting;

      expect(playAlong.played, [62]);
      expect(controller.metronomeController.store.countingIn, isNull);
    },
  );

  test(
    'given the lowest key learnt as the start-over shortcut '
    'when it is pressed on the MIDI keyboard during a song '
    'then the song starts over and the key never sounds, '
    'while the mouse still plays it',
    () async {
      await init();
      await controller.playAlongController.load('/songs/sheet.json');
      controller.midiShortcutsController.learn(
        const ActionSlotEntity(MidiShortcutEnum.startOver),
      );
      midi.send(const NoteOnEvent(21, 1));
      midi.send(const NoteOffEvent(21));
      expect(shortcuts.saved.last.actions, {
        MidiShortcutEnum.startOver: const MidiTriggerEntity.note(21),
      });
      playAlong.startedFrom.clear();

      midi.send(const NoteOnEvent(21, 1));
      midi.send(const NoteOffEvent(21));

      expect(playAlong.startedFrom, [0]);
      expect(synth.performed, isEmpty);
      expect(playAlong.played, isEmpty);

      controller.pressKey(21);
      expect((synth.performed.single as NoteOnEvent).note, 21);
    },
  );

  test(
    'given a song being listened to '
    'when its notes play '
    'then the play-along does not take them for notes the player played',
    () async {
      notesFactory.notes = const [
        PlayAlongNoteEntity(part: 'P1', note: 60, start: 0, end: 8),
      ];
      await init();
      await controller.playAlongController.load('/songs/sheet.json');

      unawaited(controller.songController.toggleListening());
      controller.songController.advance(const Duration(milliseconds: 100));

      expect((synth.performed.last as NoteOnEvent).note, 60);
      expect(playAlong.played, isEmpty);
    },
  );

  test('given notes played '
      'when they are let go, or everything is released '
      'then each leaves an entry in the trail that ends then', () async {
    await init();

    controller
      ..pressKey(60)
      ..pressKey(64)
      ..releaseKey(60);
    expect(
      [for (final n in trail.notes) (n.note, n.end != null)],
      [
        (60, true),
        (64, false),
      ],
    );

    controller.performanceController.releaseAll();
    expect(trail.notes.every((n) => n.end != null), isTrue);
  });

  test(
    'given the microphone on during a song '
    'when it hears a note '
    'then it lights up and the play-along hears it, but the synth is quiet',
    () async {
      await init();
      await controller.playAlongController.load('/songs/sheet.json');

      await controller.setMicrophone(isListening: true);
      mic.hearNote(const NoteOnEvent(60, 0.8));

      expect(held().notes, {60});
      expect(playAlong.played, [60]);
      expect(synth.performed, isEmpty);

      await controller.setMicrophone(isListening: false);
      expect(mic.stops, 1);
    },
  );

  test('given the start-over shortcut learnt '
      'when the microphone hears its note '
      'then the song starts over, as from the MIDI keyboard', () async {
    await init();
    await controller.playAlongController.load('/songs/sheet.json');
    controller.midiShortcutsController.learn(
      const ActionSlotEntity(MidiShortcutEnum.startOver),
    );
    midi.send(const NoteOnEvent(69, 1));
    midi.send(const NoteOffEvent(69));
    playAlong.startedFrom.clear();
    await controller.setMicrophone(isListening: true);

    mic.hearNote(const NoteOnEvent(69, 0.8));

    expect(playAlong.startedFrom, [0]);
    expect(playAlong.played, isEmpty);
  });

  test('given a song open whose piano you play '
      'when matching the instrument is turned on, then the piano is let go '
      'then your sound follows the piano, then nothing', () async {
    await init();
    await controller.songController.openRecentSong('/songs/sheet.json');

    await controller.practiceController.setMatchInstrument(true);
    expect(store.matched, const SynthChannelEntity.part('piano'));

    controller.practiceController.togglePart('piano');
    await Future<void>.delayed(Duration.zero);
    expect(store.matched, isNull);
  });

  test('given a note held '
      'when another output is selected '
      'then every note is let go before it switches', () async {
    const usb = AudioOutputEntity(id: 3, name: 'USB DAC');
    controller.play(const NoteOnEvent(60, 1));

    await controller.selectOutput(usb);

    expect(synth.releases, 1);
    expect(held().notes, isEmpty);
    const chosen = AudioOutputsEntity(everything: usb);
    expect(outputs.used, [chosen]);
    expect(controller.audioOutputController.store.chosen, chosen);
  });

  test('given do re mi kept from before '
      'when the app starts '
      'then the notes are named do re mi, on the sheet too', () async {
    settingsRepository.loaded = const Result.success(
      SettingsEntity(naming: NoteNamingEnum.solfege),
    );

    await init();

    expect(
      controller.settingsController.settings.naming,
      NoteNamingEnum.solfege,
    );
    expect(
      controller.playAlongController.viewStore.state.naming,
      NoteNamingEnum.solfege,
    );
  });

  test('given notes named by letter '
      'when do re mi is picked '
      'then every place names them so, and it is kept', () async {
    await init();

    await controller.setNaming(NoteNamingEnum.solfege);

    expect(
      controller.settingsController.settings.naming,
      NoteNamingEnum.solfege,
    );
    expect(
      controller.playAlongController.viewStore.state.naming,
      NoteNamingEnum.solfege,
    );
    expect(settingsRepository.saved, [
      const SettingsEntity(naming: NoteNamingEnum.solfege),
    ]);
  });

  test(
    'given a song open with what is played drawn '
    'when a key is held through two frames, then let go '
    'then each frame draws a dot at its pitch, and none once let go',
    () async {
      await init();
      await controller.playAlongController.load('/songs/sheet.json');
      List<ScoreTraceEntity> drawn() =>
          controller.playAlongController.traceController.traces.sheet.traces;

      controller.pressKey(62);
      controller.songController
        ..advance(const Duration(milliseconds: 10))
        ..advance(const Duration(milliseconds: 10));

      expect(drawn().single.note, 62);
      expect(drawn().single.points.map((p) => p.cents), [0, 0]);

      controller.releaseKey(62);
      controller.songController.advance(const Duration(milliseconds: 10));

      expect(drawn().single.points, hasLength(2));
    },
  );

  test('given the practice panel shut '
      'when it is opened '
      'then it shows open and the view is saved with it', () async {
    await init();

    await controller.layoutController.togglePracticePanel();

    expect(controller.store.practicePanelOpen, isTrue);
    expect(views.saved.last.practicePanelOpen, isTrue);
  });

  test('given the microphone off '
      'when it is turned on '
      'then it listens and that is saved', () async {
    await init();

    await controller.setMicrophone(isListening: true);

    expect(mic.isWatched, isTrue);
    expect(settingsRepository.saved.last.microphone, isTrue);
  });

  test('given the microphone left on last time '
      'when the app starts '
      'then it listens', () async {
    settingsRepository.loaded = const Result.success(
      SettingsEntity(microphone: true),
    );

    await init();

    expect(mic.isWatched, isTrue);
  });

  test('given no song open '
      'when the blank sheet is chosen and a key is played '
      'then the choice is saved and the sheet starts writing', () async {
    await init();

    await controller.freePlayController.setFreePlayView(FreePlayViewEnum.sheet);
    controller.pressKey(60);

    expect(views.saved.last.freePlayView, FreePlayViewEnum.sheet);
    expect(controller.blankSheetController.store.running, isTrue);
    expect(controller.blankSheetController.store.struck.keys, [60]);
  });

  test('given no song open '
      'when both the rising notes and the sheet are chosen and a key played '
      'then the sheet writes it and the note rises', () async {
    await init();

    await controller.freePlayController.setFreePlayView(FreePlayViewEnum.both);
    controller.pressKey(62);

    expect(controller.blankSheetController.store.struck.keys, [62]);
    expect(controller.noteTrailStore.notes.map((n) => n.note), contains(62));
  });

  test(
    'given the organ button set to a sound and a preset '
    'when it is pressed '
    'then the player has both, and its program does not reach the synth',
    () async {
      const organ = SoundEntity(
        id: 'sf2:0:19',
        name: 'Church Organ',
        family: SoundFamilyEnum.organ,
      );
      sound.lastUsedSoundFontHas(
        const Result.success([SoundEntity.synthPiano, organ]),
      );
      await init();
      await controller.hotKeysController.addSoundShortcut();
      final shortcuts = controller.midiShortcutsController;
      midi.send(const ProgramChangeEvent(19));
      await shortcuts.changeSound(
        shortcuts.store.state.shortcuts.sounds.single
            .withSound(organ)
            .withPreset('built_in:cathedralOrgan'),
      );
      synth.performedOn.clear();

      midi.send(const ProgramChangeEvent(19));
      await Future<void>.delayed(Duration.zero);

      final channel =
          (controller.soundController.store.state as SoundStoreSuccessState)
              .channel(SynthChannelEntity.input);
      expect(channel.current, organ);
      expect(channel.preset, 'built_in:cathedralOrgan');
      expect(synth.performed.whereType<ProgramChangeEvent>(), isEmpty);
    },
  );

  test(
    'given a song whose instrument the sound is matched to '
    'when a sound hot key is pressed '
    'then the instrument changes, the player with it, still matched, and the '
    'hot key sounds are kept loaded only once asked for',
    () async {
      const organ = SoundEntity(
        id: 'sf2:0:19',
        name: 'Church Organ',
        family: SoundFamilyEnum.organ,
      );
      const piano = SynthChannelEntity.part('piano');
      sound.lastUsedSoundFontHas(
        const Result.success([SoundEntity.synthPiano, organ]),
      );
      shortcuts.loaded = const Result.success(
        MidiShortcutsEntity(
          sounds: [
            SoundShortcutEntity(
              id: 0,
              trigger: MidiTriggerEntity.program(19),
              soundId: 'sf2:0:19',
              soundName: 'Church Organ',
              preset: 'built_in:cathedralOrgan',
            ),
          ],
        ),
      );
      await init();
      await controller.songController.openRecentSong('/songs/sheet.json');
      await controller.practiceController.setMatchInstrument(true);
      expect(store.matched, piano);

      midi.send(const ProgramChangeEvent(19));
      await Future<void>.delayed(Duration.zero);

      final state = store.state as SoundStoreSuccessState;
      for (final channel in [piano, SynthChannelEntity.input]) {
        expect(state.channel(channel).current, organ);
        expect(state.channel(channel).preset, 'built_in:cathedralOrgan');
      }
      expect(store.matching, isTrue);

      expect(sound.preloaded.last, isEmpty);
      await controller.hotKeysController.setKeepSoundsLoaded(true);
      expect(sound.preloaded.last, {organ});
      await controller.hotKeysController.removeSoundShortcut(0);
      expect(sound.preloaded.last, isEmpty);
    },
  );

  test(
    'given a count-in and restarting on mistakes '
    'when a wrong note is let go '
    'then the song goes back and counts in before the new try',
    () async {
      await init();
      await controller.songController.openRecentSong('/songs/sheet.json');
      controller.metronomeController.setCountIn(3);
      final song = controller.playAlongController;
      song.runController.setRestartOnMistakes(true);
      song.store.state = (song.store.state as PlayAlongStoreSuccessState)
          .copyWith(step: const PlayAlongStepEntity(quarters: 0, notes: {60}));

      controller.play(const NoteOnEvent(61, 1));
      expect(controller.metronomeController.store.countingIn, isNull);
      controller.play(const NoteOffEvent(61));

      expect(playAlong.startedFrom.last, 0);
      expect(controller.metronomeController.store.countingIn, 3);
      controller.metronomeController.stopCountIn();
    },
  );

  test(
    'given one panel at a time '
    'when another panel opens '
    'then the one open shuts, and without the setting both stay',
    () async {
      await init();
      (bool, bool, bool) open() => (
        controller.store.viewPanelOpen,
        controller.store.sheetPanelOpen,
        controller.store.metronomeOpen,
      );
      controller.layoutController
        ..toggleViewPanel()
        ..toggleSheetPanel()
        ..toggleMetronome();

      expect(open(), (true, true, true));

      await controller.layoutController.setOnePanel(true);
      expect(open(), (true, false, false));

      controller.layoutController.toggleMetronome();
      expect(open(), (false, false, true));
      controller.layoutController.toggleMetronome();
      expect(open(), (false, false, false));
    },
  );

  test('given a song left open, and the app started to open a file '
      'when it initializes '
      'then that file opens, not the song left open', () async {
    songs.recentSongs = [
      RecentSongEntity(
        path: '/scores/left_open.mxl',
        title: 'Left open',
        openedAt: DateTime(2026),
      ),
    ];
    openWith.launched = const Result.success(
      OpenedFileEntity(
        path: '/scores/minuet.mxl',
        kind: OpenedFileKindEnum.song,
      ),
    );

    await init();

    expect(songs.loaded, ['/scores/minuet.mxl']);
    expect(
      controller.playAlongController.store.state,
      isA<PlayAlongStoreSuccessState>(),
    );
  });

  test('given a song open '
      'when a file is opened with the app while it runs '
      'then the song open is let go and the file opens in its place', () async {
    await init();
    await controller.songController.openRecentSong('/scores/first.mxl');

    openWith.send(
      const OpenedFileEntity(
        path: '/scores/second.mxl',
        kind: OpenedFileKindEnum.song,
      ),
    );
    await pumpEventQueue();

    expect(songs.loaded, ['/scores/first.mxl', '/scores/second.mxl']);
    expect(
      (controller.playAlongController.store.state as PlayAlongStoreSuccessState)
          .path,
      '/scores/second.mxl',
    );
  });

  test('given a song left open, and the app started to open a SoundFont '
      'when it initializes '
      'then the song left open comes back and the SoundFont is shown, '
      'not added yet', () async {
    songs.recentSongs = [
      RecentSongEntity(
        path: '/scores/left_open.mxl',
        title: 'Left open',
        openedAt: DateTime(2026),
      ),
    ];
    openWith.launched = const Result.success(
      OpenedFileEntity(
        path: '/downloads/jeux14.sf2',
        kind: OpenedFileKindEnum.soundFont,
      ),
    );

    await init();
    await pumpEventQueue();

    expect(songs.loaded, ['/scores/left_open.mxl']);
    expect(soundFontPreview.opened, [
      const SoundFontEntity('/downloads/jeux14.sf2'),
    ]);
    expect(sound.opened, isEmpty);
  });

  test('given a song open '
      'when a SoundFont is opened with the app while it runs, then added '
      'then the song stays, and the SoundFont is used once added', () async {
    await init();
    await controller.songController.openRecentSong('/scores/first.mxl');

    openWith.send(
      const OpenedFileEntity(
        path: '/downloads/jeux14.sf2',
        kind: OpenedFileKindEnum.soundFont,
      ),
    );
    await pumpEventQueue();

    expect(
      controller.soundFontController.previewController.store.state,
      isA<SoundFontPreviewStoreSuccessState>(),
    );
    expect(sound.opened, isEmpty);

    await controller.soundFontController.add();

    expect(songs.loaded, ['/scores/first.mxl']);
    expect(soundFontPreview.closes, 1);
    expect(sound.opened, [const SoundFontEntity('/downloads/jeux14.sf2')]);
    expect(
      controller.soundFontController.previewController.store.state,
      isA<SoundFontPreviewStoreInitialState>(),
    );
  });

  test('given the sounds ready '
      'when a SoundFont is picked '
      'then it is shown before it is added', () async {
    await init();
    sound.picked = const Result.success(
      SoundFontEntity('/downloads/jeux14.sf2'),
    );

    await controller.soundFontController.choose(label: 'SoundFonts');

    expect(soundFontPreview.opened, [
      const SoundFontEntity('/downloads/jeux14.sf2'),
    ]);
    expect(sound.opened, isEmpty);
  });
}
