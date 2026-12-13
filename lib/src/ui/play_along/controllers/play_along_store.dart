import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/levels/level_entity.dart';
import '../../../domain/dto/entities/scoring/score_attempt_entity.dart';
import '../../../domain/dto/entities/play_along/live_score_entity.dart';
import '../../../domain/dto/entities/play_along/play_along_note_entity.dart';
import '../../../domain/dto/entities/play_along/play_along_step_entity.dart';
import '../../../domain/dto/entities/play_along/song_entity.dart';
import '../../../domain/dto/entities/play_along/song_place_entity.dart';

class PlayAlongStore extends ChangeNotifier
    implements ValueListenable<PlayAlongStoreState> {
  PlayAlongStoreState _state = PlayAlongStoreState.initial();

  PlayAlongStoreState get state => _state;

  set state(PlayAlongStoreState value) {
    if (identical(value, _state)) {
      return;
    }

    _state = value;
    notifyListeners();
  }

  @override
  PlayAlongStoreState get value => _state;
}

sealed class PlayAlongStoreState {
  const PlayAlongStoreState();

  factory PlayAlongStoreState.initial() = PlayAlongStoreInitialState;

  factory PlayAlongStoreState.loading() = PlayAlongStoreLoadingState;

  factory PlayAlongStoreState.failure(Failure failure) =
      PlayAlongStoreFailureState;

  factory PlayAlongStoreState.success({
    required String path,
    required SongEntity song,
    required Set<String> parts,
    required List<PlayAlongNoteEntity> notes,
    LevelEntity? level,
  }) => PlayAlongStoreSuccessState(
    path: path,
    song: song,
    parts: parts,
    notes: notes,
    level: level,
    step: null,
    listening: false,
    loopStart: null,
    loopEnd: null,
    wrongNotes: const {},
    justPlayed: const {},
    savedPlace: null,
  );
}

class PlayAlongStoreInitialState extends PlayAlongStoreState {
  const PlayAlongStoreInitialState();
}

class PlayAlongStoreLoadingState extends PlayAlongStoreState {
  const PlayAlongStoreLoadingState();
}

class PlayAlongStoreFailureState extends PlayAlongStoreState {
  const PlayAlongStoreFailureState(this.failure);

  final Failure failure;
}

class PlayAlongStoreSuccessState extends PlayAlongStoreState {
  const PlayAlongStoreSuccessState({
    required this.path,
    required this.song,
    required this.parts,
    required this.notes,
    required this.step,
    required this.listening,
    required this.loopStart,
    required this.loopEnd,
    required this.wrongNotes,
    required this.justPlayed,
    required this.savedPlace,
    this.live = const LiveScoreEntity(),
    this.level,
    this.result,
  });

  static const _unchanged = Object();

  final String path;

  final SongEntity song;

  final Set<String> parts;

  final List<PlayAlongNoteEntity> notes;

  final PlayAlongStepEntity? step;

  final bool listening;

  final double? loopStart;

  final double? loopEnd;

  final Set<int> wrongNotes;

  final Set<int> justPlayed;

  final SongPlaceEntity? savedPlace;

  final LiveScoreEntity live;

  /// The level being played, null for a song of the player's own.
  final LevelEntity? level;

  /// How the last live run went, until the next one starts.
  final ScoreAttemptEntity? result;

  /// A level counts only played whole and at its own speed.
  bool get canSaveResult {
    final result = this.result;

    return result != null &&
        (level == null || (result.whole && result.speed >= 1));
  }

  double get end => (song.score.bars * song.score.beatsPerBar).toDouble();

  double get from => loopStart ?? 0;

  double get until {
    final lastNoteStart = loopEnd;

    if (lastNoteStart == null) {
      return end;
    }

    for (final note in notes) {
      if (note.start > lastNoteStart + _sameTime) {
        return note.start;
      }
    }

    return end;
  }

  /// Where the music stops from there: at the loop's end, or the song's.
  double stopAfter(double quarters) =>
      loopEnd != null && quarters < until ? until : end;

  static const _sameTime = 1e-6;

  bool get finished => !listening && step == null;

  Set<int> get expectedNotes => listening ? const {} : step?.notes ?? const {};

  Map<int, String> get expectedFingers =>
      listening ? const {} : step?.fingers ?? const {};

  bool get hasFingering => song.score.staves.any(
    (staff) => staff.measures.any(
      (bar) => bar.any((el) => el.notes.any((n) => n.fingering != null)),
    ),
  );

  PlayAlongStoreSuccessState copyWith({
    SongEntity? song,
    Set<String>? parts,
    List<PlayAlongNoteEntity>? notes,
    Object? step = _unchanged,
    bool? listening,
    Object? loopStart = _unchanged,
    Object? loopEnd = _unchanged,
    Set<int>? wrongNotes,
    Set<int>? justPlayed,
    SongPlaceEntity? savedPlace,
    LiveScoreEntity? live,
    Object? result = _unchanged,
  }) {
    return PlayAlongStoreSuccessState(
      path: path,
      song: song ?? this.song,
      parts: parts ?? this.parts,
      notes: notes ?? this.notes,
      listening: listening ?? this.listening,
      step: identical(step, _unchanged)
          ? this.step
          : step as PlayAlongStepEntity?,
      loopStart: identical(loopStart, _unchanged)
          ? this.loopStart
          : loopStart as double?,
      loopEnd: identical(loopEnd, _unchanged)
          ? this.loopEnd
          : loopEnd as double?,
      wrongNotes: wrongNotes ?? this.wrongNotes,
      justPlayed: justPlayed ?? this.justPlayed,
      savedPlace: savedPlace ?? this.savedPlace,
      live: live ?? this.live,
      level: level,
      result: identical(result, _unchanged)
          ? this.result
          : result as ScoreAttemptEntity?,
    );
  }
}
