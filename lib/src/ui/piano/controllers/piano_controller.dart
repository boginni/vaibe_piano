import 'dart:async';

import '../../../domain/dto/entities/audio_output_entity.dart';
import '../../../domain/dto/entities/instrument_entity.dart';
import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/midi_shortcut.dart';
import '../../../domain/dto/entities/piano_control.dart';
import '../../../domain/dto/entities/sound_preset_entity.dart';
import '../../../domain/repositories/piano_repository.dart';
import '../../../domain/repositories/sound_repository.dart';
import '../../devices/controllers/audio_output_controller.dart';
import '../../devices/controllers/midi_input_controller.dart';
import '../../metronome/controllers/metronome_controller.dart';
import '../../midi_shortcuts/controllers/midi_shortcuts_controller.dart';
import '../../sound_presets/controllers/sound_presets_controller.dart';
import '../../play_along/controllers/play_along_controller.dart';
import '../../play_along/controllers/play_along_store.dart';
import 'piano_store.dart';
import 'piano_view_store.dart';

class PianoController {
  const PianoController(
    this.soundRepository,
    this.pianoRepository, {
    required this.store,
    required this.viewStore,
    required this.midiInputController,
    required this.audioOutputController,
    required this.metronomeController,
    required this.playAlongController,
    required this.midiShortcutsController,
    required this.soundPresetsController,
  });

  static const double pointerVelocity = 0.75;

  final SoundRepository soundRepository;
  final PianoRepository pianoRepository;
  final PianoStore store;
  final PianoViewStore viewStore;
  final MidiInputController midiInputController;
  final AudioOutputController audioOutputController;
  final MetronomeController metronomeController;
  final PlayAlongController playAlongController;
  final MidiShortcutsController midiShortcutsController;
  final SoundPresetsController soundPresetsController;

  Future<void> init() async {
    if (store.state is! PianoStoreInitialState) {
      return;
    }
    store.state = PianoStoreState.loading();

    final started = await soundRepository.start();
    if (started.isFailure) {
      store.state = PianoStoreState.failure(started.failure);
      started.failure.throwError();
    }

    final listed = await soundRepository.listInstruments();
    final instruments = listed.isSuccess
        ? listed.success
        : const [InstrumentEntity.synthPiano];
    final instrument = instruments.first;

    final selected = await soundRepository.selectInstrument(instrument);
    if (selected.isFailure) {
      store.state = PianoStoreState.failure(selected.failure);
      selected.failure.throwError();
    }

    store.state = PianoStoreState.ready(
      instruments: instruments,
      instrument: instrument,
      failure: listed.isFailure ? listed.failure : null,
    );
    midiInputController.watch(onEvent: _performMidi, onStopped: releaseAll);
    await Future.wait([
      audioOutputController.refresh(),
      midiShortcutsController.init(),
      soundPresetsController.init(),
    ]);

    if (listed.isFailure) {
      listed.failure.throwError();
    }
  }

  void dispose() {
    midiInputController.stopWatching();
    metronomeController.stop();
    playAlongController.stop();
    releaseAll();
  }

  // What the player plays: it sounds, then the play-along hears it.
  void perform(MidiEvent event) {
    if (!_sound(event)) {
      return;
    }
    switch (event) {
      case NoteOn(:final note):
        playAlongController.notePlayed(note);
      case NoteOff(:final note):
        playAlongController.noteReleased(note);
      default:
    }
  }

  // Whether it sounded: nothing does until the piano is ready.
  bool _sound(MidiEvent event) {
    final state = store.state;
    if (state is! PianoStoreReadyState) {
      return false;
    }
    pianoRepository.perform(event);
    store.state = state.after(event);
    return true;
  }

  // A key given a shortcut does its action instead of sounding.
  void _performMidi(MidiEvent event) {
    if (!midiShortcutsController.handle(event, _shortcut)) {
      perform(event);
    }
  }

  void _shortcut(MidiShortcut shortcut) => switch (shortcut) {
    MidiShortcut.startOver => playAlongController.startOver(),
  };

  // The play-along plays through the piano while listening, so its notes
  // sound and light up like the player's, and are let go the same way. A
  // metronome following the song clicks on the beats the cursor passes.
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
    await playAlongController.open(label: label);
    if (metronomeController.following) {
      _followSong();
    }
  }

  Future<void> openRecentSong(String path) async {
    _performAll(playAlongController.stopListening());
    await playAlongController.load(path);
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
  void _performAll(List<MidiEvent> events) {
    for (final event in events) {
      _sound(event);
    }
  }

  // Opens a panel, or shuts it when it is the one open.
  void togglePanel(PianoPanel panel) =>
      viewStore.panel = viewStore.panel == panel ? null : panel;

  void pressKey(int note) => perform(NoteOn(note, pointerVelocity));

  void releaseKey(int note) => perform(NoteOff(note));

  void setPedal({required bool pressed}) =>
      perform(SustainPedal(pressed: pressed));

  // Every control at once, as the preset has it.
  void applyPreset(SoundPresetEntity preset) {
    for (final MapEntry(:key, :value) in preset.controls.entries) {
      setControl(key, value);
    }
  }

  // The controls as they are now, to save as a preset.
  Map<PianoControl, double> get controls => switch (store.state) {
    PianoStoreReadyState(:final controls) => controls,
    _ => {for (final control in PianoControl.values) control: control.initial},
  };

  void setControl(PianoControl control, double value) =>
      perform(ControlChange(control, value));

  void setPitchBend(double amount) => perform(PitchBend(amount));

  void releaseAll() {
    pianoRepository.releaseAll();
    final state = store.state;
    if (state is PianoStoreReadyState) {
      store.state = state.released();
    }
  }

  Future<void> selectInstrument(InstrumentEntity choice) async {
    final state = store.state;
    if (state is! PianoStoreReadyState ||
        choice == (state.loadingInstrument ?? state.instrument)) {
      return;
    }
    await _loadInstrument(choice);
  }

  // Loads it even when it is the one playing: a new SoundFont reuses ids.
  Future<void> _loadInstrument(InstrumentEntity choice) async {
    releaseAll();
    store.state = (store.state as PianoStoreReadyState).copyWith(
      loadingInstrument: choice,
      failure: null,
    );

    final result = await soundRepository.selectInstrument(choice);

    final current = store.state;
    if (current is! PianoStoreReadyState ||
        current.loadingInstrument != choice) {
      return;
    }
    if (result.isFailure) {
      store.state = current.copyWith(
        loadingInstrument: null,
        failure: result.failure,
      );
      result.failure.throwError();
    }
    store.state = current.copyWith(instrument: choice, loadingInstrument: null);
  }

  // A SoundFont that reads replaces the instruments, and its first one plays.
  Future<void> chooseSoundFont({required String label}) async {
    if (store.state is! PianoStoreReadyState) {
      return;
    }
    final chosen = await soundRepository.chooseSoundFont(label: label);
    final listed = chosen.isSuccess && chosen.success
        ? await soundRepository.listInstruments()
        : null;
    final state = store.state;
    if (state is! PianoStoreReadyState) {
      return;
    }
    if (chosen.isFailure) {
      store.state = state.copyWith(failure: chosen.failure);
      chosen.failure.throwError();
    }
    if (listed == null) {
      return;
    }
    if (listed.isFailure) {
      store.state = state.copyWith(failure: listed.failure);
      listed.failure.throwError();
    }
    store.state = state.copyWith(instruments: listed.success, failure: null);
    await _loadInstrument(listed.success.first);
  }

  Future<void> selectOutput(AudioOutputEntity? output) async {
    releaseAll();
    await audioOutputController.select(output);
  }
}
