import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/instrument_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/instrument_family.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_device_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_shortcut.dart';
import 'package:vaibe_piano/src/domain/dto/entities/piano_control.dart';
import 'package:vaibe_piano/src/external/repositories/sound_preset_repository_impl.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along_note_entity.dart';
import 'package:vaibe_piano/src/domain/failures/sound_font_failure.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/audio_output_controller.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/audio_output_store.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/midi_input_controller.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/midi_input_store.dart';
import 'package:vaibe_piano/src/ui/metronome/controllers/metronome_controller.dart';
import 'package:vaibe_piano/src/ui/metronome/controllers/metronome_store.dart';
import 'package:vaibe_piano/src/ui/midi_shortcuts/controllers/midi_shortcuts_controller.dart';
import 'package:vaibe_piano/src/ui/midi_shortcuts/controllers/midi_shortcuts_store.dart';
import 'package:vaibe_piano/src/ui/sound_presets/controllers/sound_presets_controller.dart';
import 'package:vaibe_piano/src/ui/sound_presets/controllers/sound_presets_store.dart';
import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_controller.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_cursor_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_recent_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_view_store.dart';
import 'package:vaibe_piano/src/ui/piano/controllers/piano_controller.dart';
import 'package:vaibe_piano/src/ui/piano/controllers/piano_store.dart';
import 'package:vaibe_piano/src/ui/piano/controllers/piano_view_store.dart';

import '../../../fakes/fake_repositories.dart';
import '../../../fixtures/song_fixture.dart';

void main() {
  const organ = InstrumentEntity(
    id: 'sf2:1',
    name: 'Organ',
    family: InstrumentFamily.organ,
  );
  const casio = MidiDeviceEntity(id: '40:0', name: 'CASIO');

  late FakeSoundRepository sound;
  late FakePianoRepository piano;
  late FakeMidiInputRepository midi;
  late FakePlayAlongRepository playAlong;
  late FakeMetronomeRepository metronome;
  late FakeMidiShortcutRepository shortcuts;
  late PianoStore store;
  late PianoController controller;

  setUp(() {
    sound = FakeSoundRepository();
    piano = FakePianoRepository();
    midi = FakeMidiInputRepository();
    playAlong = FakePlayAlongRepository();
    metronome = FakeMetronomeRepository();
    shortcuts = FakeMidiShortcutRepository();
    store = PianoStore();
    controller = PianoController(
      sound,
      piano,
      store: store,
      viewStore: PianoViewStore(),
      midiInputController: MidiInputController(midi, store: MidiInputStore()),
      audioOutputController: AudioOutputController(
        FakeAudioOutputRepository(),
        store: AudioOutputStore(),
      ),
      metronomeController: MetronomeController(
        metronome,
        store: MetronomeStore(),
      ),
      soundPresetsController: SoundPresetsController(
        FakeSoundPresetRepository(),
        store: SoundPresetsStore(),
      ),
      midiShortcutsController: MidiShortcutsController(
        shortcuts,
        store: MidiShortcutsStore(),
      ),
      playAlongController: PlayAlongController(
        FakeSongRepository()..song = Result.success(songFixture()),
        playAlong,
        FakeSelectionExportRepository(),
        FakeFingeringRepository(),
        FakeSongPlaceRepository(),
        store: PlayAlongStore(),
        cursor: PlayAlongCursorStore(),
        viewStore: PlayAlongViewStore(),
        recentStore: PlayAlongRecentStore(),
        scoreView: ScoreViewController(
          store: ScoreViewStore(),
          playback: ScorePlaybackStore(),
        ),
      ),
    );
  });

  PianoStoreReadyState ready() => store.state as PianoStoreReadyState;

  test(
    'given the audio starts '
    'when the piano initializes '
    'then the first instrument is loaded and the MIDI input watched',
    () async {
      sound.instruments = const Result.success([
        organ,
        InstrumentEntity.synthPiano,
      ]);

      await controller.init();

      expect(ready().instrument, organ);
      expect(sound.selected, [organ]);
      expect(midi.onEvent, isNotNull);
      expect(
        controller.audioOutputController.store.state,
        isA<AudioOutputStoreReadyState>(),
      );
    },
  );

  test('given the SoundFont cannot be read '
      'when the piano initializes '
      'then the synth piano plays and the failure is shown', () async {
    sound.instruments = const Result.failure(
      SoundFontFailure('missing', StackTrace.empty),
    );

    await expectLater(controller.init(), throwsA(isA<SoundFontFailure>()));

    expect(ready().instrument, InstrumentEntity.synthPiano);
    expect(ready().failure, isA<SoundFontFailure>());
  });

  test(
    'given a ready piano with the synth piano '
    'when a SoundFont is chosen '
    'then its instruments replace the list and the first one plays',
    () async {
      await controller.init();
      sound.chosen = const Result.success(true);
      sound.instruments = const Result.success([
        organ,
        InstrumentEntity.synthPiano,
      ]);
      final releases = piano.releases;

      await controller.chooseSoundFont(label: 'SoundFonts');

      expect(sound.chooseLabels, ['SoundFonts']);
      expect(ready().instruments, [organ, InstrumentEntity.synthPiano]);
      expect(ready().instrument, organ);
      expect(sound.selected.last, organ);
      expect(piano.releases, greaterThan(releases));
    },
  );

  test('given a SoundFont whose first instrument is the one playing '
      'when another SoundFont is chosen '
      'then that instrument is loaded again from it', () async {
    sound.instruments = const Result.success([organ]);
    await controller.init();
    sound.chosen = const Result.success(true);

    await controller.chooseSoundFont(label: 'SoundFonts');

    expect(sound.selected, [organ, organ]);
    expect(ready().loadingInstrument, isNull);
  });

  test('given a ready piano '
      'when choosing a SoundFont is cancelled '
      'then nothing changes', () async {
    await controller.init();

    await controller.chooseSoundFont(label: 'SoundFonts');

    expect(ready().instruments, [InstrumentEntity.synthPiano]);
    expect(sound.selected, [InstrumentEntity.synthPiano]);
  });

  test('given a ready piano '
      'when the chosen SoundFont cannot be read '
      'then the instruments stay and the failure is shown', () async {
    await controller.init();
    sound.chosen = const Result.failure(
      SoundFontFailure('bad file', StackTrace.empty),
    );

    await expectLater(
      controller.chooseSoundFont(label: 'SoundFonts'),
      throwsA(isA<SoundFontFailure>()),
    );

    expect(ready().instruments, [InstrumentEntity.synthPiano]);
    expect(ready().failure, isA<SoundFontFailure>());
  });

  test('given a ready piano '
      'when a MIDI key is played '
      'then it sounds and shows as pressed', () async {
    await controller.init();

    midi.onEvent!(const NoteOn(60, 1));

    expect(piano.performed.single, isA<NoteOn>());
    expect(ready().pressedNotes, {60});
  });

  test('given keys held on a MIDI keyboard '
      'when the keyboard goes away '
      'then every note is released', () async {
    await controller.init();
    midi.connect(casio);
    midi.onEvent!(const NoteOn(60, 1));
    midi.onEvent!(const SustainPedal(pressed: true));

    midi.disconnect();

    expect(piano.releases, 1);
    expect(ready().pressedNotes, isEmpty);
    expect(ready().pedalDown, isFalse);
  });

  test('given a ready piano '
      'when another instrument is picked '
      'then held notes are released and it plays the new one', () async {
    sound.instruments = const Result.success([
      InstrumentEntity.synthPiano,
      organ,
    ]);
    await controller.init();
    controller.pressKey(60);

    await controller.selectInstrument(organ);

    expect(piano.releases, 1);
    expect(ready().instrument, organ);
    expect(ready().loadingInstrument, isNull);
    expect(ready().pressedNotes, isEmpty);
  });

  test('given the piano is still loading '
      'when a key is pressed '
      'then nothing plays', () {
    controller.pressKey(60);

    expect(piano.performed, isEmpty);
  });

  test(
    'given a ready piano '
    'when notes are struck and released '
    'then only the strikes reach the play-along, after the sound',
    () async {
      await controller.init();

      controller.pressKey(60);
      controller.releaseKey(60);
      controller.perform(const NoteOn(64, 0.5));

      expect(playAlong.played, [60, 64]);
      expect(piano.performed, hasLength(3));
    },
  );

  test(
    'given a song being listened to '
    'when its notes come and the song is closed '
    'then they sound through the piano, light up, and are let go',
    () async {
      playAlong.notes = const [PlayAlongNoteEntity(note: 60, start: 0, end: 8)];
      await controller.init();
      await controller.playAlongController.load('/songs/sheet.json');

      controller
        ..toggleListening()
        ..advancePlayAlong(const Duration(milliseconds: 100));

      expect((piano.performed.last as NoteOn).note, 60);
      expect(ready().pressedNotes, {60});

      controller.closeSong();

      expect((piano.performed.last as NoteOff).note, 60);
      expect(ready().pressedNotes, isEmpty);
    },
  );

  test(
    'given a 120 BPM song in 4/4 '
    'when the metronome follows it at half speed '
    'then it shows 60 BPM and clicks each beat the cursor passes',
    () async {
      await controller.init();
      await controller.playAlongController.load('/songs/sheet.json');
      controller
        ..setPlayAlongSpeed(0.5)
        ..toggleMetronomeSync();

      final settings = controller.metronomeController.store.state.settings;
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
      await controller.init();
      await controller.playAlongController.load('/songs/sheet.json');
      controller.toggleMetronomeSync();
      controller.closeSong();

      expect(controller.metronomeController.following, isFalse);
      expect(
        controller.metronomeController.store.state,
        isA<MetronomeStoreStoppedState>(),
      );
    },
  );

  test(
    'given the lowest key learnt as the start-over shortcut '
    'when it is pressed on the MIDI keyboard during a song '
    'then the song starts over and the key never sounds, '
    'while the mouse still plays it',
    () async {
      await controller.init();
      await controller.playAlongController.load('/songs/sheet.json');
      controller.midiShortcutsController.learn(MidiShortcut.startOver);
      midi.onEvent!(const NoteOn(21, 1));
      midi.onEvent!(const NoteOff(21));
      expect(shortcuts.saved.last, {MidiShortcut.startOver: 21});
      playAlong.startedFrom.clear();

      midi.onEvent!(const NoteOn(21, 1));
      midi.onEvent!(const NoteOff(21));

      expect(playAlong.startedFrom, [0]);
      expect(piano.performed, isEmpty);
      expect(playAlong.played, isEmpty);

      controller.pressKey(21);
      expect((piano.performed.single as NoteOn).note, 21);
    },
  );

  test(
    'given the controls set for an organ '
    'when the clean piano preset is applied '
    'then every control goes back to where it starts',
    () async {
      await controller.init();
      controller
        ..setControl(PianoControl.reverb, 1.7)
        ..setControl(PianoControl.delay, 0.4);

      controller.applyPreset(SoundPresetRepositoryImpl.builtIn.first);

      expect(controller.controls, {
        for (final control in PianoControl.values) control: control.initial,
      });
    },
  );

  test(
    'given a song being listened to '
    'when its notes play '
    'then the play-along does not take them for notes the player played',
    () async {
      playAlong.notes = const [PlayAlongNoteEntity(note: 60, start: 0, end: 8)];
      await controller.init();
      await controller.playAlongController.load('/songs/sheet.json');

      controller
        ..toggleListening()
        ..advancePlayAlong(const Duration(milliseconds: 100));

      expect((piano.performed.last as NoteOn).note, 60);
      expect(playAlong.played, isEmpty);
    },
  );
}
