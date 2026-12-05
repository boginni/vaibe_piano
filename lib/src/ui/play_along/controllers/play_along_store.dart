import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/play_along_note_entity.dart';
import '../../../domain/dto/entities/play_along_step_entity.dart';
import '../../../domain/dto/entities/song_entity.dart';

class PlayAlongStore extends ChangeNotifier
    implements ValueListenable<PlayAlongStoreState> {
  PlayAlongStoreState _state = PlayAlongStoreState.closed();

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

  factory PlayAlongStoreState.closed() = PlayAlongStoreClosedState;

  factory PlayAlongStoreState.loading() = PlayAlongStoreLoadingState;

  factory PlayAlongStoreState.failure(Failure failure) =
      PlayAlongStoreFailureState;

  factory PlayAlongStoreState.ready({
    required SongEntity song,
    required Set<String> parts,
    required List<PlayAlongNoteEntity> notes,
  }) => PlayAlongStoreReadyState(
    song: song,
    parts: parts,
    notes: notes,
    step: null,
    listening: false,
  );
}

class PlayAlongStoreClosedState extends PlayAlongStoreState {
  const PlayAlongStoreClosedState();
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
    required this.song,
    required this.parts,
    required this.notes,
    required this.step,
    required this.listening,
  });

  static const _unchanged = Object();

  final SongEntity song;

  // The parts being played along with; the others are only shown.
  final Set<String> parts;

  // The notes of `parts`, heard while listening.
  final List<PlayAlongNoteEntity> notes;

  // The step to play now; null once the song is played through.
  final PlayAlongStepEntity? step;

  // The song plays itself instead of waiting.
  final bool listening;

  bool get finished => !listening && step == null;

  Set<int> get expectedNotes => listening ? const {} : step?.notes ?? const {};

  PlayAlongStoreReadyState copyWith({
    Set<String>? parts,
    List<PlayAlongNoteEntity>? notes,
    Object? step = _unchanged,
    bool? listening,
  }) {
    return PlayAlongStoreReadyState(
      song: song,
      parts: parts ?? this.parts,
      notes: notes ?? this.notes,
      listening: listening ?? this.listening,
      step: identical(step, _unchanged)
          ? this.step
          : step as PlayAlongStepEntity?,
    );
  }
}
