import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/live_score_entity.dart';
import '../../../domain/dto/entities/play_along_note_entity.dart';
import '../../../domain/dto/entities/play_along_step_entity.dart';
import '../../../domain/dto/entities/song_entity.dart';
import '../../../domain/dto/entities/song_place_entity.dart';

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

  factory PlayAlongStoreState.ready({
    required String path,
    required SongEntity song,
    required Set<String> parts,
    required List<PlayAlongNoteEntity> notes,
  }) => PlayAlongStoreReadyState(
    path: path,
    song: song,
    parts: parts,
    notes: notes,
    step: null,
    listening: false,
    loopStart: null,
    loopEnd: null,
    wrongNotes: const {},
    justPlayed: const {},
    savedPlace: null,
  );
}

// No song open: before one opens and after it closes.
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

class PlayAlongStoreReadyState extends PlayAlongStoreState {
  const PlayAlongStoreReadyState({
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
  });

  static const _unchanged = Object();

  // The song's file.
  final String path;

  final SongEntity song;

  // The parts being played along with; the others are only shown.
  final Set<String> parts;

  // The notes of `parts`, heard while listening.
  final List<PlayAlongNoteEntity> notes;

  // The step to play now; null once the song is played through.
  final PlayAlongStepEntity? step;

  // The song plays itself instead of waiting.
  final bool listening;

  // When the loop's first note starts, in quarter notes; null for the
  // song's start.
  final double? loopStart;

  // When its last note starts; null for no loop.
  final double? loopEnd;

  // Keys held that were not the step's, while restarting on mistakes.
  final Set<int> wrongNotes;

  // The notes of the step played last: struck late or again, they are part
  // of that moment, not mistakes.
  final Set<int> justPlayed;

  // Where practice was last kept: the place is kept again once it moves on
  // to another bar, or the loop or the parts change.
  final SongPlaceEntity? savedPlace;

  // Practising live: how it is going since it started (or the loop came
  // round).
  final LiveScoreEntity live;

  double get end => (song.score.bars * song.score.beatsPerBar).toDouble();

  double get from => loopStart ?? 0;

  // Where playing goes back to the loop's start: at the next note after its
  // last one, so that one is played and heard whole.
  double get until {
    final last = loopEnd;
    if (last == null) {
      return end;
    }
    for (final n in notes) {
      if (n.start > last + _sameTime) {
        return n.start;
      }
    }
    return end;
  }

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

  PlayAlongStoreReadyState copyWith({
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
  }) {
    return PlayAlongStoreReadyState(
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
    );
  }
}
