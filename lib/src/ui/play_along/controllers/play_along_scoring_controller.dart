import 'dart:math' as math;

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/levels/level_entity.dart';
import '../../../domain/dto/entities/play_along/live_score_entity.dart';
import '../../../domain/dto/entities/play_along/note_hold_entity.dart';
import '../../../domain/dto/entities/play_along/practice_mode_enum.dart';
import '../../../domain/dto/entities/play_along/precision_entity.dart';
import '../../../domain/dto/entities/scoring/score_attempt_entity.dart';
import '../../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../../domain/repositories/play_along_repository.dart';
import 'play_along_cursor_store.dart';
import 'play_along_store.dart';
import 'play_along_session_store.dart';
import 'play_along_view_store.dart';

class PlayAlongScoringController {
  const PlayAlongScoringController(
    this.playAlongRepository, {
    required this.store,
    required this.cursor,
    required this.viewStore,
    required this.session,
    required this._precision,
  });

  final PrecisionEntity _precision;

  final PlayAlongRepository playAlongRepository;
  final PlayAlongStore store;
  final PlayAlongCursorStore cursor;
  final PlayAlongViewStore viewStore;
  final PlayAlongSessionStore session;

  bool get isLive =>
      viewStore.state.mode == PracticeModeEnum.live || _level != null;

  LevelEntity? get _level => switch (store.state) {
    PlayAlongStoreSuccessState(:final level) => level,
    _ => null,
  };

  /// The quarter notes a second the [cursor] runs.
  double get _pace => (cursor.timing?.bpm ?? 0) / 60 * cursor.speed;

  double _toleranceQuarters() => _precision.toleranceSeconds * _pace;

  double get _releasedAt => session.paused ? double.infinity : cursor.quarters;

  Future<void> pedal({required bool isPressed}) async {
    final holdsResult = await playAlongRepository.pedal(
      isPressed: isPressed,
      quarters: _releasedAt,
      window: _toleranceQuarters(),
    );

    _scoreHeld(_successOf(holdsResult));
  }

  T _successOf<T>(Result<T> rulesResult) {
    if (rulesResult.isFailure) {
      rulesResult.failure.throwError();
    }

    return rulesResult.success;
  }

  void _scoreHeld(List<NoteHoldEntity> holds) {
    final state = store.state;

    final hasNothingToScore =
        holds.isEmpty ||
        state is! PlayAlongStoreSuccessState ||
        state.result != null;

    if (hasNothingToScore) {
      return;
    }

    store.state = state.copyWith(
      live: holds.fold(
        state.live,
        (live, hold) => live!.held(hold),
      ),
    );
  }

  Future<void> strike(int note) async {
    final strikeResult = await playAlongRepository.strike(
      note,
      quarters: cursor.quarters,
      window: _toleranceQuarters(),
    );
    final off = _successOf(strikeResult);
    final upcomingResult = await playAlongRepository.upcoming();
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    final wasPlayed = off != null;

    final isRunning = cursor.moving;

    if (wasPlayed && isRunning == false) {
      cursor.update(untilQuarters: state.stopAfter(cursor.quarters));
    }

    final pace = _pace;
    LiveScoreEntity? live;

    if (wasPlayed) {
      live = state.live.hit(_precision.credit(pace == 0 ? 0 : off / pace));
    } else if (isRunning) {
      live = state.live.mistake();
    }

    store.state = state.copyWith(
      live: live,
      result: wasPlayed ? null : state.result,
      wrongNotes: wasPlayed || isRunning == false
          ? null
          : {...state.wrongNotes, note},
      step: _successOf(upcomingResult),
    );
  }

  Future<void> judgePassed(double quarters) async {
    final heldResult = await playAlongRepository.heldPastEnd(
      quarters,
      window: _toleranceQuarters(),
    );

    _scoreHeld(_successOf(heldResult));

    final passResult = await playAlongRepository.pass(
      quarters,
      window: _toleranceQuarters(),
    );
    final missed = _successOf(passResult);
    final upcomingResult = await playAlongRepository.upcoming();
    final nextStep = _successOf(upcomingResult);
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    final hasNothingChanged = missed.isEmpty && identical(nextStep, state.step);

    if (hasNothingChanged) {
      return;
    }

    store.state = state.copyWith(
      live: state.live.miss(missed),
      step: nextStep,
    );
  }

  bool startsSong(PlayAlongStoreSuccessState state, double quarters) {
    final hands = viewStore.state.hands;

    return !state.notes.any(
      (n) =>
          n.start < quarters - 1e-6 &&
          state.parts.contains(n.part) &&
          (hands != PlayAlongHandsEnum.right || n.right) &&
          (hands != PlayAlongHandsEnum.left || n.left),
    );
  }

  Future<ScoreAttemptEntity?> finishRun() async {
    await judgePassed(double.infinity);

    final state = store.state;

    if (state is! PlayAlongStoreSuccessState || state.live.judged == 0) {
      return null;
    }

    final live = state.live;

    final beats = state.song.score.beatsPerBar;

    return ScoreAttemptEntity(
      playedAt: DateTime.now(),
      score: live.score,
      playedNotes: live.playedNotes,
      missed: live.missed.length,
      wrong: live.wrong,
      speed: live.speed,
      letGoEarly: live.letGoEarly,
      letGoLate: live.letGoLate,
      hands: viewStore.state.hands,
      firstBar: (live.from / beats + 1e-6).floor() + 1,
      lastBar: math.max(
        1,
        (state.stopAfter(live.from) / beats - 1e-6).ceil(),
      ),
      whole: live.whole,
    );
  }

  Future<void> release(int note) async {
    final holdsResult = await playAlongRepository.release(
      note,
      quarters: _releasedAt,
      window: _toleranceQuarters(),
    );

    _scoreHeld(_successOf(holdsResult));
  }
}
