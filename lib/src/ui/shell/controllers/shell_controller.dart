import 'dart:async';

import 'package:media_playback_components/media_playback_components.dart';

import '../../../domain/dto/entities/song_view/lane_label_enum.dart';
import '../../../domain/dto/entities/devices/heard_pitch_entity.dart';
import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_shortcut_enum.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_shortcut_slot_entity.dart';
import '../../../domain/dto/entities/midi_shortcuts/sound_shortcut_entity.dart';
import '../../../domain/dto/entities/instrument_view/instrument_view_enum.dart';
import '../../../domain/dto/entities/shell/free_play_view_enum.dart';
import '../../../domain/dto/entities/shell/screen_layout_enum.dart';
import '../../../domain/dto/entities/shell/screen_view_entity.dart';
import '../../../domain/dto/entities/song_view/song_view_enum.dart';
import '../../../domain/dto/entities/play_along/song_event_entity.dart';
import '../../../domain/dto/entities/sound/sound_font_entity.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../../domain/dto/entities/settings/note_naming_enum.dart';
import '../../../domain/repositories/screen_view_repository.dart';
import '../../devices/controllers/audio_output_controller.dart';
import '../../../domain/dto/entities/devices/audio_output_entity.dart';
import '../../../domain/dto/entities/devices/audio_output_target_enum.dart';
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
import '../../play_along/controllers/play_along_view_store.dart';
import '../../practice/controllers/practice_controller.dart';
import '../../levels/controllers/levels_controller.dart';
import '../../scoring/controllers/scoring_controller.dart';
import '../../../domain/dto/entities/levels/level_entity.dart';
import '../../../domain/dto/entities/scoring/score_attempt_entity.dart';
import '../../about/controllers/about_controller.dart';
import '../../account/controllers/account_controller.dart';
import '../../local_files/controllers/local_files_controller.dart';
import '../../effects/controllers/note_effects_controller.dart';
import '../../settings/controllers/settings_controller.dart';
import '../../settings/controllers/settings_tab_enum.dart';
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
    required this.noteEffectsController,
    required this.localFilesController,
    required this.aboutController,
    required this.previewPlayer,
    this.pointerVelocity = 0.75,
  });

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
  final NoteEffectsController noteEffectsController;
  final LocalFilesController localFilesController;
  final AboutController aboutController;
  final MediaPlayerController previewPlayer;

  /// The computer keyboard and the mouse don't say how hard a key is struck.
  final double pointerVelocity;

  /// What loads without being waited for never holds up playing.
  Future<void> init({
    required List<String> letterNames,
    required List<String> solfegeNames,
  }) async {
    noteTrailStore.clock.start();

    unawaited(accountController.init());

    unawaited(levelsController.init());

    unawaited(noteEffectsController.init());

    unawaited(localFilesController.init());

    unawaited(aboutController.init());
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
      metronomeController.init(),
    ]);

    _tellMetronome();
    await _followSongOpen(keepSound: true);
    unawaited(_preloadHotKeySounds());
    _openBlankSheet();

    if (settingsController.settings.microphone) {
      await _setListening(true);
    }
  }

  /// What follows the song open: the instruments' sounds and its scores.
  Future<void> _followSongOpen({bool keepSound = false}) async {
    await Future.wait([
      _useSongInstruments(keepSound: keepSound),
      scoringController.open(switch (playAlongController.store.state) {
        PlayAlongStoreSuccessState(:final path) => path,
        _ => null,
      }),
    ]);
  }

  Future<void> _useSongInstruments({required bool keepSound}) async {
    await soundController.setUpSongInstruments(
      switch (playAlongController.store.state) {
        PlayAlongStoreSuccessState(:final song) => song.instruments,
        _ => const [],
      },
    );
    await (keepSound
        ? practiceController.matchInstrumentToPlayer()
        : practiceController.matchPlayerToInstrument());
  }

  Future<void> _initSettings() async {
    await settingsController.init();
    playAlongController.setNaming(settingsController.settings.naming);
    soundController.setReverbAdded(settingsController.settings.reverbAdded);
    noteEffectsController.setEnabled(settingsController.settings.effects);
  }

  Future<void> setEffects(bool on) async {
    noteEffectsController.setEnabled(on);
    await settingsController.setEffects(on);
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
      if (soundController.store.state is SoundStoreInitialState) {
        await soundController.init();
        await soundController.openLastUsedSoundFont();
      }
    } finally {
      if (soundController.store.state is SoundStoreSuccessState) {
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

    playAlongController.pedal(pressed: false);

    heldNotesStore.state = const HeldNotesStoreState.initial();
    keysHeldStore.notes.clear();
    noteEffectsController.releaseAll();
    blankSheetController.releaseAll();
    microphoneInputController.showKeys(const []);

    final now = noteTrailStore.now;

    for (final entry in noteTrailStore.notes) {
      entry.end ??= now;
    }
  }

  /// The effect is drawn once the song has judged the note.
  void play(MidiEvent event, {bool sound = true}) {
    _performAsPlayer(event, sound: sound);

    final blank = _blankSheetShown;

    _passToSong(event, blank: blank);

    switch (event) {
      case NoteOnEvent(:final note, :final velocity):
        noteEffectsController.noteOn(
          note,
          strength: velocity,
          wrong: _isWrong(note),
        );
      case NoteOffEvent(:final note):
        noteEffectsController.noteOff(note);
      default:
    }
  }

  bool _isWrong(int note) => switch (playAlongController.store.state) {
    PlayAlongStoreSuccessState(:final wrongNotes) => wrongNotes.contains(note),
    _ => false,
  };

  /// Until it is counted in, the song takes nothing: the pause before each try
  /// is kept. On the last beat counted, the first note may come.
  void _passToSong(MidiEvent event, {required bool blank}) {
    switch (event) {
      case NoteOnEvent(:final note) when blank:
        _keepBlankSheetTempo();
        blankSheetController.noteOn(note);
      case NoteOffEvent(:final note) when blank:
        blankSheetController.noteOff(note);
      case NoteOnEvent(:final note):
        final beatsLeft = metronomeController.store.countingIn;

        if (beatsLeft != null) {
          if (store.playbackDue || beatsLeft > 1) {
            return;
          }

          metronomeController.stopCountIn();
        }

        playAlongController.notePlayed(note);
      case NoteOffEvent(:final note):
        if (playAlongController.noteReleased(note)) {
          unawaited(_countInAgain());
        }

      case SustainPedalEvent(:final pressed):
        playAlongController.pedal(pressed: pressed);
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

  /// What the microphone hears: the song's, or the blank sheet's while shown.
  void _microphoneHeard(List<HeardPitchEntity> pitches) {
    playAlongController.heard(pitches);

    if (_blankSheetShown) {
      blankSheetController.heard(pitches);
    }
  }

  void advanceBlankSheet(Duration elapsed) {
    blankSheetController.advance(elapsed);

    if (keysHeldStore.notes.isNotEmpty) {
      blankSheetController.sounding(_keysSounding());
    }
  }

  List<HeardPitchEntity> _keysSounding() => [
    for (final note in keysHeldStore.notes) HeardPitchEntity.ofNote(note),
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
    if (!midiShortcutsController.handle(event, _runShortcut)) {
      _playKey(event);
    }
  }

  void _playKey(MidiEvent event) {
    switch (event) {
      case NoteOnEvent(:final note):
        keysHeldStore.notes.add(note);
      case NoteOffEvent(:final note):
        keysHeldStore.notes.remove(note);
      default:
    }

    play(event);

    if (event is NoteOnEvent || event is NoteOffEvent) {
      microphoneInputController.showKeys(keysHeldStore.notes);
    }
  }

  void _playMicrophone(MidiEvent event) {
    if (!midiShortcutsController.handle(event, _runShortcut)) {
      play(event, sound: false);
    }
  }

  Future<void> setMicrophone({required bool listening}) async {
    await _setListening(listening);
    await settingsController.setMicrophone(listening);
  }

  Future<void> _setListening(bool listening) => listening
      ? microphoneInputController.start(
          onEvent: _playMicrophone,
          onPitch: _microphoneHeard,
          primary: playAlongController.primary,
        )
      : microphoneInputController.stop();

  Future<void> selectMicrophone(MicrophoneEntity? microphone) =>
      microphoneInputController.select(
        microphone,
        onEvent: _playMicrophone,
        onPitch: _microphoneHeard,
        primary: playAlongController.primary,
      );

  void _runShortcut(MidiShortcutSlotEntity slot) {
    switch (slot) {
      case ActionSlotEntity(:final action):
        _runAction(action);
      case SoundSlotEntity(:final soundId):
        final shortcut = midiShortcutsController.store.state.shortcuts.sounds
            .where((s) => s.id == soundId)
            .firstOrNull;

        if (shortcut != null) {
          unawaited(_pickSound(shortcut));
        }
    }
  }

  void _runAction(MidiShortcutEnum action) => switch (action) {
    MidiShortcutEnum.startOver => unawaited(startOver()),
    MidiShortcutEnum.playback => unawaited(toggleListening()),
    MidiShortcutEnum.pause => togglePlayAlongPause(),
    MidiShortcutEnum.back => playAlongController.moveByBar(forward: false),
    MidiShortcutEnum.forward => playAlongController.moveByBar(forward: true),
    MidiShortcutEnum.loopStart => _unlessLevel(
      playAlongController.setLoopStart,
    ),
    MidiShortcutEnum.loopEnd => _unlessLevel(playAlongController.setLoopEnd),
    MidiShortcutEnum.clearLoop => playAlongController.clearLoop(),
    MidiShortcutEnum.slower => _changeSpeed(-1),
    MidiShortcutEnum.faster => _changeSpeed(1),
    MidiShortcutEnum.metronome => metronomeController.toggleRunning(),
  };

  /// A level has no loop.
  void _unlessLevel(void Function() act) {
    if (playAlongController.store.state case PlayAlongStoreSuccessState(
      level: null,
    )) {
      act();
    }
  }

  void _changeSpeed(int steps) {
    const speeds = PlayAlongViewStoreState.speeds;
    final speedIndex =
        speeds.indexOf(playAlongController.viewStore.state.speed) + steps;

    if (speedIndex >= 0 && speedIndex < speeds.length) {
      setPlayAlongSpeed(speeds[speedIndex]);
    }
  }

  Future<void> _pickSound(SoundShortcutEntity shortcut) async {
    final sounds = soundController.store.successState?.sounds ?? const [];
    final sound = shortcut.among(sounds);
    final loading = sound == null
        ? null
        : soundController.selectPlayerSound(sound);

    final preset = soundController.soundPresetsController.store.presets
        .where((p) => p.id == shortcut.preset)
        .firstOrNull;

    if (preset != null) {
      soundController.applyPlayerPreset(preset);
    }

    await loading;
  }

  /// The hot keys' sounds, loaded ahead when the player wants them to change
  /// at once.
  Future<void> _preloadHotKeySounds() async {
    final state = soundController.store.state;

    if (state is! SoundStoreSuccessState) {
      return;
    }

    await soundController.preloadSounds({
      if (settingsController.settings.keepSoundsLoaded)
        for (final shortcut
            in midiShortcutsController.store.state.shortcuts.sounds)
          ?shortcut.among(state.sounds),
    });
  }

  Future<void> setKeepSoundsLoaded(bool on) async {
    await settingsController.setKeepSoundsLoaded(on);
    await _preloadHotKeySounds();
  }

  Future<void> changeSoundShortcut(SoundShortcutEntity shortcut) async {
    await midiShortcutsController.changeSound(shortcut);
    await _preloadHotKeySounds();
  }

  Future<void> removeSoundShortcut(int id) async {
    await midiShortcutsController.removeSound(id);
    await _preloadHotKeySounds();
  }

  Future<void> pickAndOpenSoundFont({required String label}) async {
    await soundController.pickAndOpenSoundFont(label: label);
    await _preloadHotKeySounds();
  }

  Future<void> openSoundFont(SoundFontEntity soundFont) async {
    await soundController.openSoundFont(soundFont);
    await _preloadHotKeySounds();
  }

  Future<void> addSoundShortcut() async {
    final player = soundController.store.successState?.player;

    await midiShortcutsController.addSound(
      sound: player?.current,
      preset: player?.preset,
    );
    await _preloadHotKeySounds();
  }

  void pressKey(int note) => _playKey(NoteOnEvent(note, pointerVelocity));

  void releaseKey(int note) => _playKey(NoteOffEvent(note));

  void setPedal({required bool pressed}) =>
      play(SustainPedalEvent(pressed: pressed));

  /// The song holds still until it is counted in.
  void advancePlayAlong(Duration elapsed) {
    if (metronomeController.store.countingIn != null) {
      return;
    }

    final startQuarters = playAlongController.cursor.quarters;
    final previousResult = _result;

    _performAll(playAlongController.advance(elapsed));
    final result = _result;

    if (result != null && !identical(result, previousResult)) {
      unawaited(_keepBest(result));
    }

    if (keysHeldStore.notes.isNotEmpty) {
      playAlongController.sounding(_keysSounding());
    }

    final endQuarters = playAlongController.cursor.quarters;

    if (endQuarters > startQuarters) {
      metronomeController.musicMoved(startQuarters, endQuarters);
    }
  }

  /// Playback starts once the count-in is over; asked again while it counts,
  /// it doesn't start. With nothing to count it starts at once, not a moment
  /// later.
  Future<void> toggleListening() async {
    if (metronomeController.store.countingIn != null) {
      metronomeController.stopCountIn();
      return;
    }

    final state = playAlongController.store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    if (state.listening ||
        metronomeController.store.settings.countIn == 0 ||
        await _countIn(state.path, playback: true)) {
      _performAll(playAlongController.toggleListening());
    }
  }

  /// While you practise, the first note is yours, once counted in.
  Future<void> startOver() async {
    metronomeController.stopCountIn();

    final state = playAlongController.store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    if (!state.listening) {
      playAlongController.startOver();
      await _countIn(state.path);

      return;
    }

    _performAll(playAlongController.stopListening());
    playAlongController.startOver();

    if (await _countIn(state.path, playback: true)) {
      _performAll(playAlongController.toggleListening());
    }
  }

  Future<void> _countInAgain() async {
    if (playAlongController.store.state case PlayAlongStoreSuccessState(
      :final path,
    )) {
      await _countIn(path);
    }
  }

  /// Whether to start the song: it counted to the end, and nothing else was
  /// opened or started meanwhile.
  Future<bool> _countIn(String path, {bool playback = false}) async {
    store.playbackDue = playback;
    final counted = await metronomeController.countIn();

    return counted &&
        switch (playAlongController.store.state) {
          PlayAlongStoreSuccessState(path: final openPath, listening: false) =>
            openPath == path,
          _ => false,
        };
  }

  void togglePlayAlongPause() {
    metronomeController.stopCountIn();
    _performAll(playAlongController.togglePause());
  }

  Future<void> openSong({required String label}) =>
      _openSong(() => playAlongController.open(label: label));

  Future<void> openRecentSong(String path) =>
      _openSong(() => playAlongController.load(path));

  Future<void> openLevel(LevelEntity level) =>
      _openSong(() => playAlongController.openLevel(level));

  Future<void> _openSong(Future<void> Function() loadSong) async {
    metronomeController.stopCountIn();

    _performAll(playAlongController.stopListening());

    try {
      await loadSong();
    } finally {
      await _followSongOpen();
    }

    _tellMetronome();
  }

  void closeSong() {
    metronomeController.stopCountIn();

    unawaited(playAlongController.keepPlace());

    _performAll(playAlongController.stopListening());

    playAlongController.close();
    metronomeController.clearSong();
    unawaited(_followSongOpen());
  }

  ScoreAttemptEntity? get _result => switch (playAlongController.store.state) {
    PlayAlongStoreSuccessState(:final result) => result,
    _ => null,
  };

  Future<void> _keepBest(ScoreAttemptEntity result) async {
    if (result.isBestOf(scoringController.store.attempts)) {
      await saveResult();
    }
  }

  Future<void> saveResult() async {
    final state = playAlongController.store.state;

    if (state is! PlayAlongStoreSuccessState || !state.canSaveResult) {
      return;
    }

    await scoringController.save(state.path, state.result!);
    await levelsController.refresh();
  }

  Future<void> deleteAttempt(ScoreAttemptEntity attempt) async {
    final state = playAlongController.store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    await scoringController.delete(state.path, attempt);
    await levelsController.refresh();
  }

  Future<void> keepBeforeExit() async {
    await playAlongController.keepPlace();
    await soundController.flushPendingSave();
    await metronomeController.keepNow();
  }

  void setPlayAlongSpeed(double speed) {
    playAlongController.setSpeed(speed);
    _tellMetronome();
  }

  void _tellMetronome() {
    final bpm = playAlongController.bpm;
    final state = playAlongController.store.state;

    if (bpm != null && state is PlayAlongStoreSuccessState) {
      metronomeController.setSong(
        bpm: bpm,
        beatsPerBar: state.song.score.beatsPerBar,
      );
    } else {
      metronomeController.clearSong();
    }
  }

  void _performAll(List<SongEventEntity> events) {
    for (final SongEventEntity(:part, :event) in events) {
      soundController.perform(SynthChannelEntity.part(part), event);

      heldNotesStore.state = heldNotesStore.state.after(event, part: part);

      _updateTrail(event, part);

      switch (event) {
        case NoteOnEvent(:final note, :final velocity):
          noteEffectsController.noteOn(note, strength: velocity, part: part);
        case NoteOffEvent(:final note):
          noteEffectsController.noteOff(note, part: part);
        default:
      }
    }
  }

  void _performAsPlayer(MidiEvent event, {required bool sound}) {
    if (sound) {
      soundController.performAsPlayer(event);
    }

    heldNotesStore.state = heldNotesStore.state.after(event);
    _updateTrail(event, null);
  }

  void _updateTrail(MidiEvent event, String? part) {
    final trail = noteTrailStore;

    switch (event) {
      case NoteOnEvent(:final note):
        final now = trail.now;

        trail.notes
          ..removeWhere(
            (n) => n.end != null && now - n.end! > NoteTrailStore.keep,
          )
          ..add(NoteTrailItemStore(note: note, part: part, start: now));
        trail.played();
      case NoteOffEvent(:final note):
        for (final entry in trail.notes.reversed) {
          if (entry.note == note && entry.part == part && entry.end == null) {
            entry.end = trail.now;

            break;
          }
        }

      default:
    }
  }

  void toggleMetronome() {
    final open = !store.metronomeOpen;

    _shutOthers(opening: open);
    store.metronomeOpen = open;
  }

  void toggleViewPanel() {
    final open = !store.viewPanelOpen;

    _shutOthers(opening: open);
    store.viewPanelOpen = open;
  }

  void toggleSheetPanel() {
    final open = !store.sheetPanelOpen;

    _shutOthers(opening: open);
    store.sheetPanelOpen = open;
  }

  void _shutOthers({required bool opening}) {
    if (opening && settingsController.settings.onePanel) {
      store
        ..metronomeOpen = false
        ..viewPanelOpen = false
        ..sheetPanelOpen = false;
    }
  }

  /// With several open, the first in the bar stays.
  Future<void> setOnePanel(bool on) async {
    if (on) {
      store
        ..sheetPanelOpen = store.sheetPanelOpen && !store.viewPanelOpen
        ..metronomeOpen =
            store.metronomeOpen &&
            !store.viewPanelOpen &&
            !store.sheetPanelOpen;
    }

    await settingsController.setOnePanel(on);
  }

  Future<void> setComputerKeyboard(bool on) async {
    if (!on) {
      releaseAll();
    }

    await settingsController.setComputerKeyboard(on);
  }

  Future<void> togglePracticePanel() => _setView(
    store.view.copyWith(practicePanelOpen: !store.view.practicePanelOpen),
  );

  void showSettingsTab(SettingsTabEnum tab) {
    leaveSettingsTab();
    store.settingsTab = tab;
  }

  /// What was being tried or waited for there stops.
  void leaveSettingsTab() {
    metronomeController.stopPreview();
    midiShortcutsController.stopLearning();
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
    final saveResult = await viewRepository.save(view);

    if (saveResult.isFailure) {
      saveResult.failure.throwError();
    }
  }

  /// For one target, or for everything with null.
  Future<void> selectOutput(
    AudioOutputEntity? output, {
    AudioOutputTargetEnum? target,
  }) async {
    releaseAll();
    await audioOutputController.select(output, target: target);
  }
}
