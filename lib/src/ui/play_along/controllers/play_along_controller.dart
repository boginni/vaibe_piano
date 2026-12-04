import 'dart:math' as math;

import 'package:sheet_music/sheet_music.dart';

import '../../../domain/dto/entities/play_along_step_entity.dart';
import '../../../domain/dto/entities/song_entity.dart';
import '../../../domain/repositories/play_along_repository.dart';
import '../../../domain/repositories/song_repository.dart';
import 'play_along_cursor_store.dart';
import 'play_along_store.dart';

class PlayAlongController {
  const PlayAlongController(
    this.songRepository,
    this.playAlongRepository, {
    required this.store,
    required this.cursor,
    required this.scoreView,
  });

  final SongRepository songRepository;
  final PlayAlongRepository playAlongRepository;
  final PlayAlongStore store;
  final PlayAlongCursorStore cursor;
  final ScoreViewController scoreView;

  // `label` names the files offered in the file dialog.
  Future<void> open({required String label}) async {
    final picked = await songRepository.pick(label: label);
    if (picked.isFailure) {
      store.state = PlayAlongStoreState.failure(picked.failure);
      picked.failure.throwError();
    }
    final path = picked.success;
    if (path != null) {
      await load(path);
    }
  }

  Future<void> load(String path) async {
    stop();
    store.state = PlayAlongStoreState.loading();

    final result = await songRepository.load(path);
    if (result.isFailure) {
      store.state = PlayAlongStoreState.failure(result.failure);
      result.failure.throwError();
    }

    final song = result.success;
    scoreView.load(song.score, song.timing);
    store.state = PlayAlongStoreState.ready(song: song, parts: _yours(song));
    startFrom(0);
  }

  void startFrom(double quarters) {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    store.state = state.copyWith(step: null);
    cursor.update(
      timing: state.song.timing,
      quarters: quarters,
      until: quarters,
      playing: true,
    );
    playAlongRepository.start(
      state.song,
      parts: state.parts,
      from: quarters,
      onStep: _reach,
    );
  }

  void startOver() => startFrom(0);

  void seek(Duration at) {
    final timing = cursor.timing;
    if (timing != null) {
      startFrom(math.max(0, timing.quartersAt(at.inMicroseconds / 1e6)));
    }
  }

  void togglePart(String part) {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    final parts = {...state.parts};
    if (!parts.remove(part)) {
      parts.add(part);
    }
    store.state = state.copyWith(parts: parts);
    startFrom(state.step?.quarters ?? cursor.quarters);
  }

  // On the piano's hot path.
  void notePlayed(int note) => playAlongRepository.notePlayed(note);

  // Called every frame: the cursor runs at the song's tempo up to the step
  // waiting to be played.
  void advance(Duration by) {
    final timing = cursor.timing;
    if (timing == null || !cursor.moving) {
      return;
    }
    final quarters =
        cursor.quarters + by.inMicroseconds / 1e6 * timing.bpm / 60;
    cursor.update(quarters: math.min(cursor.until, quarters));
  }

  void close() {
    stop();
    store.state = PlayAlongStoreState.closed();
  }

  void stop() {
    playAlongRepository.stop();
    cursor.update(playing: false);
  }

  // The piano parts, or the first one with pitches when there is none.
  static Set<String> _yours(SongEntity song) {
    final pitched = song.parts.where(song.isPitched);
    final pianos = pitched
        .where(
          (part) =>
              part.toLowerCase().contains('piano') ||
              song.partName(part).toLowerCase().contains('piano'),
        )
        .toSet();
    return pianos.isNotEmpty ? pianos : pitched.take(1).toSet();
  }

  void _reach(PlayAlongStepEntity? step) {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    // Played before the cursor got there: it jumps to what was played, so
    // it never waits on notes already done.
    final played = state.step;
    final quarters = played != null && cursor.quarters < played.quarters
        ? played.quarters
        : cursor.quarters;
    final score = state.song.score;
    cursor.update(
      quarters: quarters,
      until: step?.quarters ?? (score.bars * score.beatsPerBar).toDouble(),
    );
    store.state = state.copyWith(step: step);
  }
}
