import 'dart:async';

import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_shortcut_enum.dart';
import '../../../domain/dto/entities/instrument_view/instrument_view_enum.dart';
import '../../../domain/dto/entities/shell/screen_layout_enum.dart';
import '../../../domain/dto/entities/shell/screen_view_entity.dart';
import '../../../domain/dto/entities/song_view/song_view_enum.dart';
import '../../../domain/dto/entities/play_along/song_event_entity.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../../domain/dto/entities/settings/note_naming_enum.dart';
import '../../../domain/repositories/screen_view_repository.dart';
import '../../devices/controllers/audio_output_controller.dart';
import '../../../domain/dto/entities/devices/audio_output_entity.dart';
import '../../../domain/dto/entities/devices/microphone_entity.dart';
import '../../../domain/dto/entities/shell/sheet_width_enum.dart';
import '../../devices/controllers/microphone_input_controller.dart';
import '../../devices/controllers/midi_input_controller.dart';
import '../../metronome/controllers/metronome_controller.dart';
import '../../midi_shortcuts/controllers/midi_shortcuts_controller.dart';
import '../../sound/controllers/sound_controller.dart';
import '../../sound/controllers/sound_store.dart';
import '../../play_along/controllers/play_along_controller.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../practice/controllers/practice_controller.dart';
import '../../settings/controllers/settings_controller.dart';
import '../../instrument_view/piano/controllers/piano_store.dart';
import '../../instrument_view/violin/controllers/violin_store.dart';
import 'held_notes_store.dart';
import 'note_trail_store.dart';
import 'shell_store.dart';

class ShellController {
  const ShellController(
    this.viewRepository, {
    required this.store,
    required this.heldNotesStore,
    required this.noteTrailStore,
    required this.pianoStore,
    required this.violinStore,
    required this.soundController,
    required this.midiInputController,
    required this.microphoneInputController,
    required this.audioOutputController,
    required this.metronomeController,
    required this.playAlongController,
    required this.midiShortcutsController,
    required this.practiceController,
    required this.settingsController,
  });

  static const double pointerVelocity = 0.75;

  final ScreenViewRepository viewRepository;
  final ShellStore store;
  final HeldNotesStore heldNotesStore;
  final NoteTrailStore noteTrailStore;
  final PianoStore pianoStore;
  final ViolinStore violinStore;
  final SoundController soundController;
  final MidiInputController midiInputController;
  final MicrophoneInputController microphoneInputController;
  final AudioOutputController audioOutputController;
  final MetronomeController metronomeController;
  final PlayAlongController playAlongController;
  final MidiShortcutsController midiShortcutsController;
  final PracticeController practiceController;
  final SettingsController settingsController;

  Future<void> init({
    required List<String> letterNames,
    required List<String> solfegeNames,
  }) async {
    noteTrailStore.clock.start();
    await Future.wait([
      _initSound(),
      _connectInput(),
      microphoneInputController.restore(),
      playAlongController.init(
        letterNames: letterNames,
        solfegeNames: solfegeNames,
      ),
      _loadView(),
      _initSettings(),
    ]);
    await _useSongInstruments();
  }

  Future<void> _useSongInstruments() async {
    await soundController.useInstruments(
      switch (playAlongController.store.state) {
        PlayAlongStoreReadyState(:final song) => song.instruments,
        _ => const [],
      },
    );
    await practiceController.matchInput();
  }

  Future<void> _initSettings() async {
    await settingsController.init();
    playAlongController.setNaming(settingsController.settings.naming);
  }

  Future<void> setNaming(NoteNamingEnum naming) async {
    await settingsController.setNaming(naming);
    playAlongController.setNaming(naming);
  }

  Future<void> _initSound() async {
    try {
      await soundController.init();
    } finally {
      if (soundController.store.state is SoundStoreReadyState) {
        await audioOutputController.refresh();
        await audioOutputController.restore();
      }
    }
  }

  Future<void> _connectInput() async {
    midiInputController.watch(onEvent: _playMidi, onStopped: releaseAll);
    await midiShortcutsController.init();
  }

  Future<void> _loadView() async {
    final result = await viewRepository.load();
    if (result.isFailure) {
      result.failure.throwError();
    }
    store.view = result.success;
  }

  void dispose() {
    midiInputController.stopWatching();
    unawaited(microphoneInputController.stop());
    metronomeController.stop();
    playAlongController.stop();
    releaseAll();
  }

  void releaseAll() {
    soundController.releaseAll();
    heldNotesStore.state = const HeldNotesStoreState();
    final now = noteTrailStore.now;
    for (final entry in noteTrailStore.notes) {
      entry.end ??= now;
    }
  }

  void play(MidiEvent event, {bool sound = true}) {
    _perform(SynthChannelEntity.input, event, sound: sound);
    switch (event) {
      case NoteOn(:final note):
        playAlongController.notePlayed(note);
      case NoteOff(:final note):
        playAlongController.noteReleased(note);
      default:
    }
  }

  void _playMidi(MidiEvent event) {
    if (!midiShortcutsController.handle(event, _shortcut)) {
      play(event);
    }
  }

  void _playMicrophone(MidiEvent event) {
    if (!midiShortcutsController.handle(event, _shortcut)) {
      play(event, sound: false);
    }
  }

  Future<void> setMicrophone({required bool listening}) => listening
      ? microphoneInputController.start(
          onEvent: _playMicrophone,
          onPitch: playAlongController.heard,
        )
      : microphoneInputController.stop();

  Future<void> selectMicrophone(MicrophoneEntity? microphone) =>
      microphoneInputController.select(
        microphone,
        onEvent: _playMicrophone,
        onPitch: playAlongController.heard,
      );

  void _shortcut(MidiShortcutEnum shortcut) => switch (shortcut) {
    MidiShortcutEnum.startOver => playAlongController.startOver(),
  };

  void pressKey(int note) => play(NoteOn(note, pointerVelocity));

  void releaseKey(int note) => play(NoteOff(note));

  void setPedal({required bool pressed}) =>
      play(SustainPedal(pressed: pressed));

  void advancePlayAlong(Duration by) {
    final from = playAlongController.cursor.quarters;
    _performAll(playAlongController.advance(by));
    final to = playAlongController.cursor.quarters;
    if (to > from) {
      metronomeController.clickStepsBetween(from, to);
    }
  }

  void toggleListening() => _performAll(playAlongController.toggleListening());

  Future<void> openSong({required String label}) async {
    _performAll(playAlongController.stopListening());
    try {
      await playAlongController.open(label: label);
    } finally {
      await _useSongInstruments();
    }
    if (metronomeController.followingSong) {
      _followSong();
    }
  }

  Future<void> openRecentSong(String path) async {
    _performAll(playAlongController.stopListening());
    try {
      await playAlongController.load(path);
    } finally {
      await _useSongInstruments();
    }
    if (metronomeController.followingSong) {
      _followSong();
    }
  }

  void closeSong() {
    unawaited(playAlongController.keepPlace());
    _performAll(playAlongController.stopListening());
    if (metronomeController.followingSong) {
      metronomeController.stop();
    }
    playAlongController.close();
    unawaited(_useSongInstruments());
  }

  void setPlayAlongSpeed(double speed) {
    playAlongController.setSpeed(speed);
    if (metronomeController.followingSong) {
      _followSong();
    }
  }

  void toggleMetronomeSync() => metronomeController.followingSong
      ? metronomeController.stop()
      : _followSong();

  void _followSong() {
    final bpm = playAlongController.bpm;
    final state = playAlongController.store.state;
    if (bpm != null && state is PlayAlongStoreReadyState) {
      metronomeController.followSong(
        bpm: bpm,
        beatsPerBar: state.song.score.beatsPerBar,
      );
    }
  }

  void _performAll(List<SongEventEntity> events) {
    for (final SongEventEntity(:part, :event) in events) {
      soundController.perform(SynthChannelEntity.part(part), event);
      heldNotesStore.state = heldNotesStore.state.after(event, part: part);
      _trail(event, part);
    }
  }

  void _perform(
    SynthChannelEntity channel,
    MidiEvent event, {
    bool sound = true,
  }) {
    if (sound) {
      soundController.perform(channel, event);
    }
    heldNotesStore.state = heldNotesStore.state.after(event);
    _trail(event, null);
  }

  void _trail(MidiEvent event, String? part) {
    final trail = noteTrailStore;
    switch (event) {
      case NoteOn(:final note):
        final now = trail.now;
        trail.notes
          ..removeWhere(
            (n) => n.end != null && now - n.end! > NoteTrailStore.keep,
          )
          ..add(NoteTrailEntry(note: note, part: part, start: now));
        trail.played();
      case NoteOff(:final note):
        for (final entry in trail.notes.reversed) {
          if (entry.note == note && entry.part == part && entry.end == null) {
            entry.end = trail.now;
            break;
          }
        }
      default:
    }
  }

  void toggleMetronome() => store.metronomeOpen = !store.metronomeOpen;

  void toggleViewPanel() => store.viewPanelOpen = !store.viewPanelOpen;

  void toggleSheetPanel() => store.sheetPanelOpen = !store.sheetPanelOpen;

  void togglePracticePanel() =>
      store.practicePanelOpen = !store.practicePanelOpen;

  void togglePlaybackPanel() =>
      store.playbackPanelOpen = !store.playbackPanelOpen;

  Future<void> setLayout(ScreenLayoutEnum layout) =>
      _setView(store.view.copyWith(layout: layout));

  Future<void> setSongView(SongViewEnum songView) =>
      _setView(store.view.copyWith(songView: songView));

  Future<void> setSheetWidth(SheetWidthEnum sheetWidth) =>
      _setView(store.view.copyWith(sheetWidth: sheetWidth));

  Future<void> setInstrumentView(InstrumentViewEnum instrumentView) =>
      _setView(store.view.copyWith(instrumentView: instrumentView));

  Future<void> _setView(ScreenViewEntity view) async {
    store.view = view;
    final saved = await viewRepository.save(view);
    if (saved.isFailure) {
      saved.failure.throwError();
    }
  }

  Future<void> selectOutput(AudioOutputEntity? output) async {
    releaseAll();
    await audioOutputController.select(output);
  }
}
