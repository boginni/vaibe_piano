import 'dart:async';
import 'dart:math' as math;

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/play_along/live_score_entity.dart';
import '../../../domain/dto/entities/play_along/practice_mode_enum.dart';
import '../../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../../domain/dto/entities/play_along/play_along_step_entity.dart';
import '../../../domain/repositories/play_along_repository.dart';
import 'play_along_cursor_store.dart';
import 'play_along_store.dart';
import 'play_along_view_store.dart';
import 'play_along_scoring_controller.dart';
import 'play_along_trace_controller.dart';
import 'play_along_view_controller.dart';

class PlayAlongRunController {
  const PlayAlongRunController(
    this.playAlongRepository, {
    required this.store,
    required this.cursor,
    required this.viewStore,
    required this.viewController,
    required this.traceController,
    required this.scoringController,
  });

  final PlayAlongRepository playAlongRepository;
  final PlayAlongStore store;
  final PlayAlongCursorStore cursor;
  final PlayAlongViewStore viewStore;
  final PlayAlongViewController viewController;
  final PlayAlongTraceController traceController;
  final PlayAlongScoringController scoringController;

  Future<void> startFrom(double quarters) async {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    traceController.clear();

    if (state.listening) {
      cursor.update(
        quarters: quarters,
        untilQuarters: state.stopAfter(quarters),
        isPlaying: true,
      );

      return;
    }

    if (scoringController.isLive) {
      await _startLive(state, quarters);

      return;
    }

    store.state = state.copyWith(step: null, result: null);
    cursor.update(
      timing: state.song.timing,
      quarters: quarters,
      untilQuarters: quarters,
      isPlaying: true,
      speed: viewStore.state.speed,
    );
    await _startWaiting(state, quarters);
  }

  Future<void> _startWaiting(
    PlayAlongStoreSuccessState state,
    double quarters,
  ) async {
    final startResult = await playAlongRepository.start(
      state.song,
      parts: state.parts,
      hands: viewStore.state.hands,
      fromQuarters: quarters,
      untilQuarters: state.stopAfter(quarters),
    );

    reachStep(_successOf(startResult));
  }

  Future<void> _startLive(
    PlayAlongStoreSuccessState state,
    double quarters,
  ) async {
    final startResult = await playAlongRepository.startLive(
      state.song,
      parts: state.parts,
      hands: viewStore.state.hands,
      fromQuarters: quarters,
      untilQuarters: state.stopAfter(quarters),
    );
    final firstStep = _successOf(startResult);
    final countResult = await playAlongRepository.countLiveNotes();
    final startQuarters = firstStep?.quarters ?? quarters;

    store.state = state.copyWith(
      step: firstStep,
      wrongNotes: const {},
      live: LiveScoreEntity(
        totalNotes: _successOf(countResult),
        from: startQuarters,
        whole:
            state.loopEnd == null &&
            scoringController.startsSong(state, startQuarters),
        speed: viewStore.state.speed,
      ),
      result: null,
    );

    cursor.update(
      timing: state.song.timing,
      quarters: startQuarters,
      untilQuarters: startQuarters,
      isPlaying: true,
      speed: viewStore.state.speed,
    );
  }

  void startOver() {
    final state = store.state;

    if (state is PlayAlongStoreSuccessState) {
      startFrom(state.from);
    }
  }

  void moveByBar({required bool isForward}) {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    final beats = state.song.score.beatsPerBar;

    final quarters = state.listening
        ? cursor.quarters
        : state.step?.quarters ?? cursor.quarters;

    final bar = isForward
        ? ((quarters + 1e-6) / beats).floor() + 1
        : ((quarters - 1e-6) / beats).ceil() - 1;
    final barStart = math.max(0, bar) * beats.toDouble();

    if (barStart < state.end) {
      startFrom(barStart);
    }
  }

  void seek(Duration time) {
    final timing = cursor.timing;

    if (timing != null) {
      startFrom(math.max(0, timing.quartersAt(time.inMicroseconds / 1e6)));
    }
  }

  int? get bpm => switch (store.state) {
    PlayAlongStoreSuccessState(:final song) => song.timing.bpmAt(
      viewStore.state.speed,
    ),
    _ => null,
  };

  void setSpeed(double speed) {
    viewController.update((s) => s.copyWith(speed: speed));
    cursor.update(speed: speed);
    final state = store.state;

    if (state is PlayAlongStoreSuccessState) {
      store.state = state.copyWith(live: state.live.at(speed));
    }
  }

  void setLoopStart() {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    final start = _noteAt(state);

    final end = state.loopEnd;

    store.state = state.copyWith(
      loopStart: start,
      loopEnd: end != null && end >= start ? end : null,
    );

    startFrom(start);
  }

  void setLoopEnd() {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    final note = _noteAt(state);

    final start = state.from;

    store.state = note < start
        ? state.copyWith(loopStart: note, loopEnd: start)
        : state.copyWith(loopStart: start, loopEnd: note);

    startOver();
  }

  void clearLoop() {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    store.state = state.copyWith(loopStart: null, loopEnd: null);
    startFrom(state.step?.quarters ?? cursor.quarters);
  }

  double _noteAt(PlayAlongStoreSuccessState state) {
    if (state.step case final step? when !state.listening) {
      return step.quarters;
    }

    var noteStart = 0.0;

    for (final note in state.notes) {
      if (note.start > cursor.quarters + 1e-6) {
        break;
      }

      noteStart = note.start;
    }

    return noteStart;
  }

  void togglePart(String part) {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    final parts = {...state.parts};

    final wasTicked = parts.remove(part);

    if (wasTicked == false) {
      parts.add(part);
    }

    store.state = state.copyWith(parts: parts);

    startFrom(state.step?.quarters ?? cursor.quarters);
  }

  void setHands(PlayAlongHandsEnum hands) {
    viewController.update((s) => s.copyWith(hands: hands));
    final state = store.state;

    if (state is PlayAlongStoreSuccessState && state.listening == false) {
      startFrom(state.step?.quarters ?? cursor.quarters);
    }
  }

  void setPracticeMode(PracticeModeEnum mode) {
    if (mode == viewStore.state.mode) {
      return;
    }

    viewController.update((s) => s.copyWith(mode: mode));
    final state = store.state;

    if (state is PlayAlongStoreSuccessState && state.listening == false) {
      startFrom(state.step?.quarters ?? cursor.quarters);
    }
  }

  void setRestartOnMistakes(bool isOn) {
    viewController.update((s) => s.copyWith(restartOnMistakes: isOn));
    final state = store.state;

    if (isOn == false && state is PlayAlongStoreSuccessState) {
      store.state = state.copyWith(wrongNotes: const {});
    }
  }

  void restartAtMistake() {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    if (state.loopStart != null || state.loopEnd != null) {
      startFrom(state.from);

      return;
    }

    final beats = state.song.score.beatsPerBar;
    final quarters = state.step?.quarters ?? cursor.quarters;

    startFrom(((quarters + 1e-6) / beats).floor() * beats.toDouble());
  }

  void reachStep(PlayAlongStepEntity? step) {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    final playedStep = state.step;
    final quarters = playedStep != null && cursor.quarters < playedStep.quarters
        ? playedStep.quarters
        : cursor.quarters;

    cursor.update(
      quarters: quarters,
      untilQuarters: step?.quarters ?? state.stopAfter(quarters),
    );

    store.state = state.copyWith(
      step: step,
      justPlayed: playedStep?.notes ?? const {},
    );
  }

  void stop() {
    unawaited(_stopRules());
    cursor.heard.clear();
    cursor.update(isPlaying: false);
  }

  Future<void> _stopRules() async {
    final stopResult = await playAlongRepository.stop();

    _successOf(stopResult);
  }

  T _successOf<T>(Result<T> rulesResult) {
    if (rulesResult.isFailure) {
      rulesResult.failure.throwError();
    }

    return rulesResult.success;
  }
}
