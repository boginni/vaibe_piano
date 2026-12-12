import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:media_playback_components/media_playback_components.dart';
import 'package:vaibe_piano/src/ui/account/controllers/account_controller.dart';
import 'package:vaibe_piano/src/ui/levels/controllers/levels_controller.dart';
import 'package:vaibe_piano/src/ui/levels/controllers/levels_store.dart';
import 'package:vaibe_piano/src/ui/scoring/controllers/scoring_controller.dart';
import 'package:vaibe_piano/src/ui/scoring/controllers/scoring_store.dart';
import 'package:vaibe_piano/src/ui/account/controllers/account_store.dart';
import 'package:vaibe_piano/src/external/repositories/sheet_writing_repository_impl.dart';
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
import 'package:vaibe_piano/src/domain/dto/entities/midi_shortcuts/midi_shortcut_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/play_along_note_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/shell/screen_layout_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/shell/screen_view_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_entity.dart';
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
import 'package:vaibe_piano/src/ui/midi_shortcuts/controllers/midi_shortcuts_controller.dart';
import 'package:vaibe_piano/src/ui/midi_shortcuts/controllers/midi_shortcuts_store.dart';
import 'package:vaibe_piano/src/ui/practice/controllers/practice_controller.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_controller.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/audio_output_entity.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_controller.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_cursor_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_recent_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_session_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_trace_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_view_store.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/held_notes_store.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/keys_held_store.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/note_trail_store.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/shell_controller.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/shell_store.dart';
import 'package:vaibe_piano/src/ui/settings/controllers/settings_controller.dart';
import 'package:vaibe_piano/src/ui/settings/controllers/settings_store.dart';
import 'package:vaibe_piano/src/domain/dto/entities/settings/settings_entity.dart';
import 'package:vaibe_piano/src/ui/sound_presets/controllers/sound_presets_controller.dart';
import 'package:vaibe_piano/src/ui/sound_presets/controllers/sound_presets_store.dart';

import '../../../fakes/fake_repositories.dart';
import '../../../fixtures/song_fixture.dart';

void main() {
  const casio = MidiDeviceEntity(id: '40:0', name: 'CASIO');

  late FakeSoundRepository sound;
  late FakeSynthRepository synth;
  late FakeMidiInputRepository midi;
  late FakeMicrophoneInputRepository mic;
  late FakePlayAlongRepository playAlong;
  late FakeMetronomeRepository metronome;
  late FakeMidiShortcutRepository shortcuts;
  late FakeScreenViewRepository views;
  late FakeSettingsRepository settingsRepository;
  late FakeAudioOutputRepository outputs;
  late SoundStore store;
  late NoteTrailStore trail;
  late HeldNotesStore heldNotes;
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
      FakeSoundChoiceRepository(),
      store: store,
      soundPresetsController: SoundPresetsController(
        FakeSoundPresetRepository(),
        store: SoundPresetsStore(),
      ),
    );
    final playAlongController = PlayAlongController(
      FakeSongRepository()..song = Result.success(songFixture()),
      playAlong,
      FakeSelectionExportRepository(),
      FakeFingeringRepository(),
      FakeSongPlaceRepository(),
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
    controller = ShellController(
      views,
      store: ShellStore(),
      heldNotesStore: heldNotes,
      keysHeldStore: KeysHeldStore(),
      previewPlayer: MediaPlayerController(
        store: MediaPlayerStore(),
        engines: const [],
      ),
      blankSheetController: BlankSheetController(
        const SheetWritingRepositoryImpl(),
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

  Future<void> init() => controller.init(
    letterNames: const ['C', 'D', 'E', 'F', 'G', 'A', 'B'],
    solfegeNames: const ['Do', 'Re', 'Mi', 'Fa', 'Sol', 'La', 'Si'],
  );

  SoundStoreReadyState ready() => store.state as SoundStoreReadyState;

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
      expect(midi.onEvent, isNotNull);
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
      sound.sounds = const Result.failure(
        SoundFontFailure('missing', StackTrace.empty),
      );

      await expectLater(init(), throwsA(isA<SoundFontFailure>()));
      midi.onEvent!(const NoteOn(60, 1));

      expect(held().notes, {60});
    },
  );

  test(
    'given the audio cannot start '
    'when a MIDI key is played '
    'then nothing sounds, but it lights up and the play-along hears it',
    () async {
      sound.started = const Result.failure(
        AudioEngineFailure('no device', StackTrace.empty),
      );
      await expectLater(init(), throwsA(isA<AudioEngineFailure>()));

      midi.onEvent!(const NoteOn(60, 1));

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

      await controller.setLayout(ScreenLayoutEnum.instrument);

      expect(controller.store.view.layout, ScreenLayoutEnum.instrument);
      expect(views.saved.single.layout, ScreenLayoutEnum.instrument);
    },
  );

  test('given a sound ready '
      'when a MIDI key is played '
      'then it sounds and shows as pressed', () async {
    await init();

    midi.onEvent!(const NoteOn(60, 1));

    expect(synth.performed.single, isA<NoteOn>());
    expect(held().notes, {60});
  });

  test('given keys held on a MIDI keyboard '
      'when the keyboard goes away '
      'then every note is released', () async {
    await init();
    midi.connect(casio);
    midi.onEvent!(const NoteOn(60, 1));
    midi.onEvent!(const SustainPedal(pressed: true));

    midi.disconnect();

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
      controller.play(const NoteOn(64, 0.5));

      expect(playAlong.played, [60, 64]);
      expect(synth.performedBy(SynthChannelEntity.input), hasLength(3));
    },
  );

  test(
    'given a song being listened to '
    'when its notes come and the song is closed '
    'then they sound through the synth, light up, and are let go',
    () async {
      playAlong.notes = const [
        PlayAlongNoteEntity(part: 'P1', note: 60, start: 0, end: 8),
      ];
      await init();
      await controller.playAlongController.load('/songs/sheet.json');

      controller
        ..toggleListening()
        ..advancePlayAlong(const Duration(milliseconds: 100));

      expect((synth.performed.last as NoteOn).note, 60);
      expect(synth.performedOn.last.$1, const SynthChannelEntity.part('P1'));
      expect(held().notes, {60});
      expect(held().parts, {60: 'P1'});

      controller.closeSong();

      expect((synth.performed.last as NoteOff).note, 60);
      expect(held().notes, isEmpty);
    },
  );

  test(
    'given a 120 BPM song in 4/4 '
    'when the metronome follows it at half speed '
    'then it shows 60 BPM and clicks each beat the cursor passes',
    () async {
      await init();
      await controller.playAlongController.load('/songs/sheet.json');
      controller
        ..setPlayAlongSpeed(0.5)
        ..toggleMetronomeSync();

      final settings = controller.metronomeController.store.settings;
      expect((settings.bpm, settings.beatsPerBar), (60, 4));
      expect(metronome.running, isFalse);

      controller.playAlongController.listen();
      for (var t = 0; t < 2600; t += 10) {
        controller.advancePlayAlong(const Duration(milliseconds: 10));
      }

      expect(metronome.steps, [0, 1, 2]);
    },
  );

  test(
    'given the metronome following a song '
    'when the song is closed '
    'then the metronome stops',
    () async {
      await init();
      await controller.playAlongController.load('/songs/sheet.json');
      controller.toggleMetronomeSync();
      controller.closeSong();

      expect(controller.metronomeController.followingSong, isFalse);
      expect(controller.metronomeController.store.running, isFalse);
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
      controller.midiShortcutsController.learn(MidiShortcutEnum.startOver);
      midi.onEvent!(const NoteOn(21, 1));
      midi.onEvent!(const NoteOff(21));
      expect(shortcuts.saved.last, {MidiShortcutEnum.startOver: 21});
      playAlong.startedFrom.clear();

      midi.onEvent!(const NoteOn(21, 1));
      midi.onEvent!(const NoteOff(21));

      expect(playAlong.startedFrom, [0]);
      expect(synth.performed, isEmpty);
      expect(playAlong.played, isEmpty);

      controller.pressKey(21);
      expect((synth.performed.single as NoteOn).note, 21);
    },
  );

  test(
    'given a song being listened to '
    'when its notes play '
    'then the play-along does not take them for notes the player played',
    () async {
      playAlong.notes = const [
        PlayAlongNoteEntity(part: 'P1', note: 60, start: 0, end: 8),
      ];
      await init();
      await controller.playAlongController.load('/songs/sheet.json');

      controller
        ..toggleListening()
        ..advancePlayAlong(const Duration(milliseconds: 100));

      expect((synth.performed.last as NoteOn).note, 60);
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

    controller.releaseAll();
    expect(trail.notes.every((n) => n.end != null), isTrue);
  });

  test(
    'given the microphone on during a song '
    'when it hears a note '
    'then it lights up and the play-along hears it, but the synth is quiet',
    () async {
      await init();
      await controller.playAlongController.load('/songs/sheet.json');

      await controller.setMicrophone(listening: true);
      mic.onEvent!(const NoteOn(60, 0.8));

      expect(held().notes, {60});
      expect(playAlong.played, [60]);
      expect(synth.performed, isEmpty);

      await controller.setMicrophone(listening: false);
      expect(mic.stops, 1);
    },
  );

  test('given the start-over shortcut learnt '
      'when the microphone hears its note '
      'then the song starts over, as from the MIDI keyboard', () async {
    await init();
    await controller.playAlongController.load('/songs/sheet.json');
    controller.midiShortcutsController.learn(MidiShortcutEnum.startOver);
    midi.onEvent!(const NoteOn(69, 1));
    midi.onEvent!(const NoteOff(69));
    playAlong.startedFrom.clear();
    await controller.setMicrophone(listening: true);

    mic.onEvent!(const NoteOn(69, 0.8));

    expect(playAlong.startedFrom, [0]);
    expect(playAlong.played, isEmpty);
  });

  test('given a song open whose piano you play '
      'when matching the instrument is turned on, then the piano is let go '
      'then your sound follows the piano, then nothing', () async {
    await init();
    await controller.openRecentSong('/songs/sheet.json');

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
    controller.play(const NoteOn(60, 1));

    await controller.selectOutput(usb);

    expect(synth.releases, 1);
    expect(held().notes, isEmpty);
    expect(outputs.selected, [usb]);
    expect(controller.audioOutputController.store.selected, usb);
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
          controller.playAlongController.traces.sheet.traces;

      controller
        ..pressKey(62)
        ..advancePlayAlong(const Duration(milliseconds: 10))
        ..advancePlayAlong(const Duration(milliseconds: 10));

      expect(drawn().single.note, 62);
      expect(drawn().single.points.map((p) => p.$2), [0, 0]);

      controller
        ..releaseKey(62)
        ..advancePlayAlong(const Duration(milliseconds: 10));

      expect(drawn().single.points, hasLength(2));
    },
  );

  test('given the practice panel shut '
      'when it is opened '
      'then it shows open and the view is saved with it', () async {
    await init();

    await controller.togglePracticePanel();

    expect(controller.store.practicePanelOpen, isTrue);
    expect(views.saved.last.practicePanelOpen, isTrue);
  });

  test('given the microphone off '
      'when it is turned on '
      'then it listens and that is saved', () async {
    await init();

    await controller.setMicrophone(listening: true);

    expect(mic.onEvent, isNotNull);
    expect(settingsRepository.saved.last.microphone, isTrue);
  });

  test('given the microphone left on last time '
      'when the app starts '
      'then it listens', () async {
    settingsRepository.loaded = const Result.success(
      SettingsEntity(microphone: true),
    );

    await init();

    expect(mic.onEvent, isNotNull);
  });

  test('given no song open '
      'when the blank sheet is chosen and a key is played '
      'then the choice is saved and the sheet starts writing', () async {
    await init();

    await controller.setFreePlayView(FreePlayViewEnum.sheet);
    controller.pressKey(60);

    expect(views.saved.last.freePlayView, FreePlayViewEnum.sheet);
    expect(controller.blankSheetController.store.running, isTrue);
    expect(controller.blankSheetController.store.struck.keys, [60]);
  });

  test('given no song open '
      'when both the rising notes and the sheet are chosen and a key played '
      'then the sheet writes it and the note rises', () async {
    await init();

    await controller.setFreePlayView(FreePlayViewEnum.both);
    controller.pressKey(62);

    expect(controller.blankSheetController.store.struck.keys, [62]);
    expect(controller.noteTrailStore.notes.map((n) => n.note), contains(62));
  });
}
