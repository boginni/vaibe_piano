import 'dart:math' as math;

import '../../../domain/dto/entities/levels/level_entity.dart';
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
  });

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

  PrecisionEntity get _precision => switch (_level) {
    final level? => PrecisionEntity(toleranceSeconds: level.toleranceSeconds),
    null => const PrecisionEntity(),
  };

  /// Quarter notes a second, as fast as the cursor runs.
  double get _pace => (cursor.timing?.bpm ?? 0) / 60 * cursor.speed;

  double _toleranceQuarters() => _precision.toleranceSeconds * _pace;

  /// Letting go while paused is no fault.
  double get _releasedAt => session.paused ? double.infinity : cursor.quarters;

  void pedal({required bool pressed}) => _scoreUnheld(
    playAlongRepository.pedal(
      pressed: pressed,
      quarters: _releasedAt,
      window: _toleranceQuarters(),
    ),
  );

  void _scoreUnheld(List<double> unheld) {
    final state = store.state;

    if (unheld.isEmpty ||
        state is! PlayAlongStoreSuccessState ||
        state.result != null) {
      return;
    }

    store.state = state.copyWith(
      live: unheld.fold(
        state.live,
        (live, missingShare) => live!.letGo(missingShare),
      ),
    );
  }

  /// Before the first note nothing counts, right or wrong.
  void strike(PlayAlongStoreSuccessState state, int note) {
    final off = playAlongRepository.strike(
      note,
      quarters: cursor.quarters,
      window: _toleranceQuarters(),
    );

    final played = off != null;

    final running = cursor.moving;

    if (played && !running) {
      cursor.update(until: state.stopAfter(cursor.quarters));
    }

    final pace = _pace;

    store.state = state.copyWith(
      live: played
          ? state.live.hit(_precision.credit(pace == 0 ? 0 : off / pace))
          : running
          ? state.live.mistake()
          : null,
      result: played ? null : state.result,
      wrongNotes: played || !running ? null : {...state.wrongNotes, note},
      step: playAlongRepository.upcoming(),
    );
  }

  void judgePassed(double quarters) {
    final missed = playAlongRepository.pass(
      quarters,
      window: _toleranceQuarters(),
    );

    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    final nextStep = playAlongRepository.upcoming();

    if (missed.isEmpty && identical(nextStep, state.step)) {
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

  /// The run is over: what was left unplayed is missed, and it is scored.
  ScoreAttemptEntity? finishRun() {
    judgePassed(double.infinity);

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
      hands: viewStore.state.hands,
      firstBar: (live.from / beats + 1e-6).floor() + 1,
      lastBar: math.max(
        1,
        (state.stopAfter(live.from) / beats - 1e-6).ceil(),
      ),
      whole: live.whole,
    );
  }

  void dismissResult() {
    final state = store.state;

    if (state is PlayAlongStoreSuccessState) {
      store.state = state.copyWith(result: null);
    }
  }

  void release(int note) => _scoreUnheld(
    playAlongRepository.release(
      note,
      quarters: _releasedAt,
      window: _toleranceQuarters(),
    ),
  );
}
