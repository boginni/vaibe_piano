import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../sound/controllers/sound_store.dart';
import '../../instrument_view/piano/controllers/piano_controller.dart';

import 'dart:async';

import '../../metronome/controllers/metronome_controller.dart';
import '../../sound/controllers/sound_controller.dart';
import '../../play_along/controllers/play_along_controller.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../practice/controllers/practice_controller.dart';
import '../../levels/controllers/levels_controller.dart';
import '../../scoring/controllers/scoring_controller.dart';
import '../../../domain/dto/entities/levels/level_entity.dart';
import '../../../domain/dto/entities/scoring/score_attempt_entity.dart';
import 'keys_held_store.dart';
import 'shell_performance_controller.dart';
import 'shell_store.dart';

class ShellSongController {
  const ShellSongController({
    required this.store,
    required this.keysHeldStore,
    required this.performanceController,
    required this.playAlongController,
    required this.practiceController,
    required this.soundController,
    required this.metronomeController,
    required this.scoringController,
    required this.levelsController,
    required this.pianoController,
  });

  final ShellStore store;
  final KeysHeldStore keysHeldStore;
  final ShellPerformanceController performanceController;
  final PlayAlongController playAlongController;
  final PracticeController practiceController;
  final SoundController soundController;
  final MetronomeController metronomeController;
  final ScoringController scoringController;
  final LevelsController levelsController;
  final PianoController pianoController;

  /// What follows the song open: the instruments' sounds and its scores.
  Future<void> followSongOpen({bool keepSound = false}) async {
    await Future.wait([
      _useSongInstruments(keepSound: keepSound),
      scoringController.open(switch (playAlongController.store.state) {
        PlayAlongStoreSuccessState(:final path) => path,
        _ => null,
      }),
    ]);
  }

  Future<void> _useSongInstruments({required bool keepSound}) async {
    final songState = playAlongController.store.state;

    await soundController.setUpSongInstruments(switch (songState) {
      PlayAlongStoreSuccessState(:final song) => song.instruments,
      _ => const [],
    });

    await (keepSound
        ? practiceController.matchInstrumentToPlayer()
        : practiceController.matchPlayerToInstrument());

    if (songState case PlayAlongStoreSuccessState(:final savedPlace?)) {
      for (final part in savedPlace.mutedParts) {
        soundController.setMuted(SynthChannelEntity.part(part), muted: true);
      }
    }

    _followMutedParts();
  }

  /// Off in playback, and off the song view too while that is chosen.
  void setMuted(SynthChannelEntity channel, {required bool muted}) {
    soundController.setMuted(channel, muted: muted);
    _followMutedParts();
  }

  void _followMutedParts() {
    playAlongController.viewController.setMutedParts(
      switch (soundController.store.state) {
        SoundStoreSuccessState(:final channels) =>
          channels.entries
              .where((channelEntry) => channelEntry.value.muted)
              .map((channelEntry) => channelEntry.key.part)
              .nonNulls
              .toSet(),
        _ => const {},
      },
    );
  }

  Future<void> openSong({required String label}) =>
      _openSong(() => playAlongController.open(label: label));

  Future<void> openRecentSong(String path) =>
      _openSong(() => playAlongController.load(path));

  Future<void> openLevel(LevelEntity level) =>
      _openSong(() => playAlongController.openLevel(level));

  Future<void> _openSong(Future<void> Function() loadSong) async {
    metronomeController.stopCountIn();

    performanceController.performAll(
      playAlongController.playbackController.stopListening(),
    );

    try {
      await loadSong();
    } finally {
      await followSongOpen();
    }

    tellMetronome();
  }

  void closeSong() {
    metronomeController.stopCountIn();

    unawaited(playAlongController.keepPlace());

    performanceController.performAll(
      playAlongController.playbackController.stopListening(),
    );

    playAlongController.close();
    metronomeController.clearSong();
    unawaited(followSongOpen());
  }

  /// The song holds still until it is counted in.
  void advance(Duration elapsed) {
    if (metronomeController.store.countingIn != null) {
      return;
    }

    final startQuarters = playAlongController.cursor.quarters;
    final previousResult = _result;

    performanceController.performAll(playAlongController.advance(elapsed));
    final result = _result;

    final isNewResult =
        result != null && identical(result, previousResult) == false;

    if (isNewResult) {
      unawaited(_keepBest(result));
    }

    if (keysHeldStore.notes.isNotEmpty) {
      playAlongController.traceController.sounding(
        performanceController.keysSounding(),
      );
    }

    if (playAlongController.store.state case PlayAlongStoreSuccessState(
      :final step?,
    )) {
      pianoController.followNotes(step.notes);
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

    final togglesAtOnce =
        state.listening || metronomeController.store.settings.countIn == 0;
    final isReadyToToggle =
        togglesAtOnce || await _countIn(state.path, playback: true);

    if (isReadyToToggle) {
      performanceController.performAll(
        playAlongController.playbackController.toggleListening(),
      );
    }
  }

  /// While you practise, the first note is yours, once counted in.
  Future<void> startOver() async {
    metronomeController.stopCountIn();

    final state = playAlongController.store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    if (state.listening == false) {
      playAlongController.runController.startOver();
      await _countIn(state.path);

      return;
    }

    performanceController.performAll(
      playAlongController.playbackController.stopListening(),
    );
    playAlongController.runController.startOver();

    if (await _countIn(state.path, playback: true)) {
      performanceController.performAll(
        playAlongController.playbackController.toggleListening(),
      );
    }
  }

  Future<void> countInAgain() async {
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

  void togglePause() {
    metronomeController.stopCountIn();
    performanceController.performAll(
      playAlongController.playbackController.togglePause(),
    );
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

    if (state is! PlayAlongStoreSuccessState || state.canSaveResult == false) {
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

  void setSpeed(double speed) {
    playAlongController.runController.setSpeed(speed);
    tellMetronome();
  }

  void tellMetronome() {
    final bpm = playAlongController.runController.bpm;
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
}
