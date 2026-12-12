import 'dart:async';
import 'dart:math' as math;

import 'package:media_playback_components/media_playback_components.dart';

import '../../../domain/dto/entities/song_view/lane_label_enum.dart';
import '../../../domain/dto/entities/devices/heard_pitch_entity.dart';
import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_shortcut_enum.dart';
import '../../../domain/dto/entities/instrument_view/instrument_view_enum.dart';
import '../../../domain/dto/entities/shell/free_play_view_enum.dart';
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
import '../../practice/controllers/practice_tab_enum.dart';
import '../../levels/controllers/levels_controller.dart';
import '../../scoring/controllers/scoring_controller.dart';
import '../../../domain/dto/entities/levels/level_entity.dart';
import '../../../domain/dto/entities/scoring/score_attempt_entity.dart';
import '../../account/controllers/account_controller.dart';
import '../../settings/controllers/settings_controller.dart';
import '../../instrument_view/piano/controllers/piano_store.dart';
import '../../instrument_view/violin/controllers/violin_store.dart';
import '../../blank_sheet/controllers/blank_sheet_controller.dart';
import 'held_notes_store.dart';
import 'keys_held_store.dart';
import 'note_trail_store.dart';
import 'shell_store.dart';

class ShellController {
  const ShellController(
    this.viewRepository, {
    required this.store,
    required this.heldNotesStore,
    required this.keysHeldStore,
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
    required this.accountController,
    required this.levelsController,
    required this.scoringController,
    required this.blankSheetController,
    required this.previewPlayer,
  });

  static const double pointerVelocity = 0.75;

  final ScreenViewRepository viewRepository;
  final ShellStore store;
  final HeldNotesStore heldNotesStore;
  final KeysHeldStore keysHeldStore;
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
  final AccountController accountController;
  final LevelsController levelsController;
  final ScoringController scoringController;
  final BlankSheetController blankSheetController;
  final MediaPlayerController previewPlayer;

  Future<void> init({
    required List<String> letterNames,
    required List<String> solfegeNames,
  }) async {
    noteTrailStore.clock.start();
    // The account never holds up playing.
    unawaited(accountController.init());
    unawaited(levelsController.init());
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
    await _followSongOpen(keepSound: true);
    _openBlankSheet();
    if (settingsController.settings.microphone) {
      await _listen(true);
    }
  }

  // What follows the song open: the instruments' sounds and its scores.
  Future<void> _followSongOpen({bool keepSound = false}) async {
    await Future.wait([
      _useSongInstruments(keepSound: keepSound),
      scoringController.open(switch (playAlongController.store.state) {
        PlayAlongStoreReadyState(:final path) => path,
        _ => null,
      }),
    ]);
  }

  Future<void> _useSongInstruments({required bool keepSound}) async {
    await soundController.useInstruments(
      switch (playAlongController.store.state) {
        PlayAlongStoreReadyState(:final song) => song.instruments,
        _ => const [],
      },
    );
    await practiceController.matchInput(keepInput: keepSound);
  }

  Future<void> _initSettings() async {
    await settingsController.init();
    playAlongController.setNaming(settingsController.settings.naming);
    soundController.setReverbAdded(settingsController.settings.reverbAdded);
  }

  Future<void> setReverbAdded(bool added) async {
    soundController.setReverbAdded(added);
    await settingsController.setReverbAdded(added);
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
    accountController.close();
    midiInputController.stopWatching();
    unawaited(microphoneInputController.stop());
    metronomeController.stop();
    playAlongController.stop();
    releaseAll();
  }

  void releaseAll() {
    soundController.releaseAll();
    heldNotesStore.state = const HeldNotesStoreState();
    keysHeldStore.notes.clear();
    blankSheetController.releaseAll();
    microphoneInputController.showKeys(const []);
    final now = noteTrailStore.now;
    for (final entry in noteTrailStore.notes) {
      entry.end ??= now;
    }
  }

  void play(MidiEvent event, {bool sound = true}) {
    _perform(SynthChannelEntity.input, event, sound: sound);
    final blank = _blankSheetShown;
    switch (event) {
      case NoteOn(:final note) when blank:
        _keepBlankSheetTempo();
        blankSheetController.noteOn(note);
      case NoteOff(:final note) when blank:
        blankSheetController.noteOff(note);
      case NoteOn(:final note):
        playAlongController.notePlayed(note);
      case NoteOff(:final note):
        playAlongController.noteReleased(note);
      default:
    }
  }

  bool get _blankSheetShown =>
      store.view.freePlayView.showsSheet &&
      playAlongController.store.state is PlayAlongStoreInitialState;

  void _keepBlankSheetTempo() {
    final settings = metronomeController.store.settings;
    blankSheetController.setTempo(
      bpm: settings.bpm,
      beatsPerBar: settings.beatsPerBar,
    );
  }

  void _openBlankSheet() {
    final settings = metronomeController.store.settings;
    blankSheetController
      ..setOptions(
        notes: store.view.blankSheetNotes,
        dots: store.view.blankSheetDots,
      )
      ..open(
        store.view.instrumentView,
        bpm: settings.bpm,
        beatsPerBar: settings.beatsPerBar,
      );
  }

  void clearBlankSheet() => _openBlankSheet();

  // What the microphone hears: the song's, or the blank sheet's while shown.
  void _heard(List<HeardPitchEntity> pitches) {
    playAlongController.heard(pitches);
    if (_blankSheetShown) {
      blankSheetController.heard(pitches);
    }
  }

  void advanceBlankSheet(Duration by) {
    blankSheetController.advance(by);
    if (keysHeldStore.notes.isNotEmpty) {
      blankSheetController.sounding(_keysSounding());
    }
  }

  List<HeardPitchEntity> _keysSounding() => [
    for (final note in keysHeldStore.notes)
      HeardPitchEntity(
        frequency: 440 * math.pow(2, (note - 69) / 12).toDouble(),
        note: note,
        cents: 0,
      ),
  ];

  Future<void> setFreePlayView(FreePlayViewEnum view) async {
    releaseAll();
    await _setView(store.view.copyWith(freePlayView: view));
    _openBlankSheet();
  }

  Future<void> setBlankSheetNotes(bool on) async {
    await _setView(store.view.copyWith(blankSheetNotes: on));
    blankSheetController.setOptions(notes: on, dots: store.view.blankSheetDots);
  }

  Future<void> setBlankSheetDots(bool on) async {
    await _setView(store.view.copyWith(blankSheetDots: on));
    blankSheetController.setOptions(
      notes: store.view.blankSheetNotes,
      dots: on,
    );
  }

  Future<void> setLaneLabel(LaneLabelEnum label) =>
      _setView(store.view.copyWith(laneLabel: label));

  void _playMidi(MidiEvent event) {
    if (!midiShortcutsController.handle(event, _shortcut)) {
      _playKey(event);
    }
  }

  void _playKey(MidiEvent event) {
    switch (event) {
      case NoteOn(:final note):
        keysHeldStore.notes.add(note);
      case NoteOff(:final note):
        keysHeldStore.notes.remove(note);
      default:
    }
    play(event);
    if (event is NoteOn || event is NoteOff) {
      microphoneInputController.showKeys(keysHeldStore.notes);
    }
  }

  void _playMicrophone(MidiEvent event) {
    if (!midiShortcutsController.handle(event, _shortcut)) {
      play(event, sound: false);
    }
  }

  Future<void> setMicrophone({required bool listening}) async {
    await _listen(listening);
    await settingsController.setMicrophone(listening);
  }

  Future<void> _listen(bool listening) => listening
      ? microphoneInputController.start(
          onEvent: _playMicrophone,
          onPitch: _heard,
          primary: playAlongController.primary,
        )
      : microphoneInputController.stop();

  Future<void> selectMicrophone(MicrophoneEntity? microphone) =>
      microphoneInputController.select(
        microphone,
        onEvent: _playMicrophone,
        onPitch: _heard,
        primary: playAlongController.primary,
      );

  void _shortcut(MidiShortcutEnum shortcut) => switch (shortcut) {
    MidiShortcutEnum.startOver => playAlongController.startOver(),
  };

  void pressKey(int note) => _playKey(NoteOn(note, pointerVelocity));

  void releaseKey(int note) => _playKey(NoteOff(note));

  void setPedal({required bool pressed}) =>
      play(SustainPedal(pressed: pressed));

  void advancePlayAlong(Duration by) {
    final from = playAlongController.cursor.quarters;
    _performAll(playAlongController.advance(by));
    if (keysHeldStore.notes.isNotEmpty) {
      playAlongController.sounding(_keysSounding());
    }
    final to = playAlongController.cursor.quarters;
    if (to > from) {
      metronomeController.clickStepsBetween(from, to);
    }
  }

  void toggleListening() => _performAll(playAlongController.toggleListening());

  void togglePlayAlongPause() => _performAll(playAlongController.togglePause());

  Future<void> openSong({required String label}) =>
      _open(() => playAlongController.open(label: label));

  Future<void> openRecentSong(String path) =>
      _open(() => playAlongController.load(path));

  Future<void> openLevel(LevelEntity level) =>
      _open(() => playAlongController.openLevel(level));

  Future<void> _open(Future<void> Function() open) async {
    _performAll(playAlongController.stopListening());
    try {
      await open();
    } finally {
      await _followSongOpen();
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
    unawaited(_followSongOpen());
  }

  Future<void> saveResult() async {
    final state = playAlongController.store.state;
    if (state is! PlayAlongStoreReadyState || !state.canSaveResult) {
      return;
    }
    await scoringController.save(state.path, state.result!);
    await levelsController.refresh();
  }

  Future<void> deleteAttempt(ScoreAttemptEntity attempt) async {
    final state = playAlongController.store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    await scoringController.delete(state.path, attempt);
    await levelsController.refresh();
  }

  Future<void> keepBeforeExit() async {
    await playAlongController.keepPlace();
    await soundController.keepNow();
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

  Future<void> togglePracticePanel() => _setView(
    store.view.copyWith(practicePanelOpen: !store.view.practicePanelOpen),
  );

  void showPracticeTab(PracticeTabEnum tab) => store.practiceTab = tab;

  // The sound in the status bar: opens the practice panel on it, and shuts
  // it when it is already there.
  Future<void> toggleSoundTab() async {
    final shown =
        store.practicePanelOpen && store.practiceTab == PracticeTabEnum.sound;
    store.practiceTab = PracticeTabEnum.sound;
    if (shown || !store.practicePanelOpen) {
      await togglePracticePanel();
    }
  }

  void togglePlaybackPanel() =>
      store.playbackPanelOpen = !store.playbackPanelOpen;

  Future<void> setLayout(ScreenLayoutEnum layout) =>
      _setView(store.view.copyWith(layout: layout));

  Future<void> setSongView(SongViewEnum songView) =>
      _setView(store.view.copyWith(songView: songView));

  Future<void> setSheetWidth(SheetWidthEnum sheetWidth) =>
      _setView(store.view.copyWith(sheetWidth: sheetWidth));

  Future<void> setInstrumentView(InstrumentViewEnum instrumentView) async {
    await _setView(store.view.copyWith(instrumentView: instrumentView));
    releaseAll();
    _openBlankSheet();
  }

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
