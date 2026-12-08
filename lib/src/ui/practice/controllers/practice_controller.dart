import 'dart:async';

import '../../../domain/dto/entities/audio_output_entity.dart';
import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/midi_shortcut_enum.dart';
import '../../../domain/dto/entities/instrument_view_enum.dart';
import '../../../domain/dto/entities/practice_layout_enum.dart';
import '../../../domain/dto/entities/practice_view_entity.dart';
import '../../../domain/dto/entities/song_view_enum.dart';
import '../../../domain/dto/entities/song_event_entity.dart';
import '../../../domain/dto/entities/synth_channel_entity.dart';
import '../../../domain/repositories/practice_view_repository.dart';
import '../../devices/controllers/audio_output_controller.dart';
import '../../../domain/dto/entities/microphone_entity.dart';
import '../../../domain/dto/entities/sheet_width_enum.dart';
import '../../devices/controllers/microphone_input_controller.dart';
import '../../devices/controllers/midi_input_controller.dart';
import '../../metronome/controllers/metronome_controller.dart';
import '../../midi_shortcuts/controllers/midi_shortcuts_controller.dart';
import '../../sound/controllers/sound_controller.dart';
import '../../sound/controllers/sound_store.dart';
import '../../play_along/controllers/play_along_controller.dart';
import '../../play_along/controllers/play_along_store.dart';
import 'held_notes_store.dart';
import 'note_trail_store.dart';
import 'practice_view_store.dart';

// Ties the inputs, the sound, the instrument view and the song together: a
// note from any input sounds (if a sound is ready), lights up, then the
// play-along hears it. None of them knows about the others.
class PracticeController {
  const PracticeController(
    this.viewRepository, {
    required this.viewStore,
    required this.heldNotesStore,
    required this.noteTrailStore,
    required this.soundController,
    required this.midiInputController,
    required this.microphoneInputController,
    required this.audioOutputController,
    required this.metronomeController,
    required this.playAlongController,
    required this.midiShortcutsController,
  });

  static const double pointerVelocity = 0.75;

  final PracticeViewRepository viewRepository;
  final PracticeViewStore viewStore;
  final HeldNotesStore heldNotesStore;
  final NoteTrailStore noteTrailStore;
  final SoundController soundController;
  final MidiInputController midiInputController;
  final MicrophoneInputController microphoneInputController;
  final AudioOutputController audioOutputController;
  final MetronomeController metronomeController;
  final PlayAlongController playAlongController;
  final MidiShortcutsController midiShortcutsController;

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
    ]);
    await _useSongInstruments();
  }

  // Each instrument of the song open gets its own sound, and the player's
  // matches theirs when they ask.
  Future<void> _useSongInstruments() async {
    await soundController.useInstruments(
      switch (playAlongController.store.state) {
        PlayAlongStoreReadyState(:final song) => song.instruments,
        _ => const [],
      },
    );
    await _matchInput();
  }

  Future<void> setMatchInstrument(bool on) async {
    soundController.store.matching = on;
    await _matchInput();
  }

  // The first instrument of the song you play, in the score's order.
  Future<void> _matchInput() {
    final state = playAlongController.store.state;
    final yours =
        soundController.store.matching && state is PlayAlongStoreReadyState
        ? state.song.instruments
              .where((i) => state.parts.contains(i.part))
              .firstOrNull
        : null;
    return soundController.matchInput(
      yours == null ? null : SynthChannelEntity.part(yours.part),
    );
  }

  void togglePart(String part) {
    playAlongController.togglePart(part);
    unawaited(_matchInput());
  }

  // The outputs are listed once the audio runs. A SoundFont that can't be
  // read still leaves a sound ready (the synth piano), so they are listed
  // before that failure is thrown.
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

  // The inputs play whether or not there is a sound.
  Future<void> _connectInput() async {
    midiInputController.watch(onEvent: _playMidi, onStopped: releaseAll);
    await midiShortcutsController.init();
  }

  Future<void> _loadView() async {
    final result = await viewRepository.load();
    if (result.isFailure) {
      result.failure.throwError();
    }
    viewStore.view = result.success;
  }

  void dispose() {
    midiInputController.stopWatching();
    unawaited(microphoneInputController.stop());
    metronomeController.stop();
    playAlongController.stop();
    releaseAll();
  }

  // Every note let go, in the sound and on the instrument view.
  void releaseAll() {
    soundController.releaseAll();
    heldNotesStore.state = const HeldNotesStoreState();
    final now = noteTrailStore.now;
    for (final entry in noteTrailStore.notes) {
      entry.end ??= now;
    }
  }

  // What the player plays, from any input: it sounds (unless `sound` is off:
  // the microphone hears an instrument already sounding) and lights up, then
  // the play-along hears it.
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

  // A key given a shortcut does its action instead of sounding.
  void _playMidi(MidiEvent event) {
    if (!midiShortcutsController.handle(event, _shortcut)) {
      play(event);
    }
  }

  // The notes the microphone hears come as the MIDI keyboard's do, so a
  // shortcut's key works on it too, but the synth stays quiet.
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

  // The play-along plays through the instrument while listening, so its
  // notes sound and light up like the player's, and are let go the same way.
  // A metronome following the song clicks on the beats the cursor passes.
  void advancePlayAlong(Duration by) {
    final from = playAlongController.cursor.quarters;
    _performAll(playAlongController.advance(by));
    final to = playAlongController.cursor.quarters;
    if (to > from) {
      metronomeController.clickBetween(from, to);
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
    if (metronomeController.following) {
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
    if (metronomeController.following) {
      _followSong();
    }
  }

  void closeSong() {
    unawaited(playAlongController.keepPlace());
    _performAll(playAlongController.stopListening());
    if (metronomeController.following) {
      metronomeController.stop();
    }
    playAlongController.close();
    unawaited(_useSongInstruments());
  }

  void setPlayAlongSpeed(double speed) {
    playAlongController.setSpeed(speed);
    if (metronomeController.following) {
      _followSong();
    }
  }

  void toggleMetronomeSync() => metronomeController.following
      ? metronomeController.stop()
      : _followSong();

  void _followSong() {
    final bpm = playAlongController.bpm;
    final state = playAlongController.store.state;
    if (bpm != null && state is PlayAlongStoreReadyState) {
      metronomeController.follow(
        bpm: bpm,
        beatsPerBar: state.song.score.beatsPerBar,
      );
    }
  }

  // What the song plays itself (listening, the other hand): it sounds and
  // lights up, but isn't the player's, so the play-along doesn't hear it.
  void _performAll(List<SongEventEntity> events) {
    for (final SongEventEntity(:part, :event) in events) {
      soundController.perform(SynthChannelEntity.part(part), event);
      heldNotesStore.state = heldNotesStore.state.after(event, part: part);
      _trail(event, part);
    }
  }

  // On the player's channel, so the song's instruments and the player can
  // sound differently, even on the same note.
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

  // On the notes' path: an entry per note, dropped once it has risen out of
  // sight.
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

  void toggleMetronome() => viewStore.metronomeOpen = !viewStore.metronomeOpen;

  void toggleViewPanel() => viewStore.viewPanelOpen = !viewStore.viewPanelOpen;

  void toggleSheetPanel() =>
      viewStore.sheetPanelOpen = !viewStore.sheetPanelOpen;

  void togglePracticePanel() =>
      viewStore.practicePanelOpen = !viewStore.practicePanelOpen;

  void togglePlaybackPanel() =>
      viewStore.playbackPanelOpen = !viewStore.playbackPanelOpen;

  Future<void> setLayout(PracticeLayoutEnum layout) =>
      _setView(viewStore.view.copyWith(layout: layout));

  Future<void> setSongView(SongViewEnum songView) =>
      _setView(viewStore.view.copyWith(songView: songView));

  Future<void> setSheetWidth(SheetWidthEnum sheetWidth) =>
      _setView(viewStore.view.copyWith(sheetWidth: sheetWidth));

  Future<void> setInstrumentView(InstrumentViewEnum instrumentView) =>
      _setView(viewStore.view.copyWith(instrumentView: instrumentView));

  Future<void> _setView(PracticeViewEntity view) async {
    viewStore.view = view;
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
