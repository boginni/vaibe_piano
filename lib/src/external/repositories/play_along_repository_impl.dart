import '../../domain/dto/entities/play_along_hands_enum.dart';
import '../../domain/dto/entities/play_along_note_entity.dart';
import '../../domain/dto/entities/play_along_step_entity.dart';
import '../../domain/dto/entities/song_entity.dart';
import '../../domain/repositories/play_along_repository.dart';
import '../dto/models/play_along_note_model.dart';
import '../dto/models/play_along_step_model.dart';

// Waits on each step until every one of its notes is struck; with either
// hand, all of one hand's; with one hand, only the steps that hand plays,
// for its notes. Wrong notes are let go; a note held from before has to be
// struck again.
class PlayAlongRepositoryImpl implements PlayAlongRepository {
  List<PlayAlongStepEntity> _steps = const [];
  int _next = 0;
  final Set<int> _struck = {};
  PlayAlongHandsEnum _hands = PlayAlongHandsEnum.both;
  void Function(PlayAlongStepEntity? step)? _onStep;

  @override
  void start(
    SongEntity song, {
    required Set<String> parts,
    required PlayAlongHandsEnum hands,
    required double from,
    double? until,
    required void Function(PlayAlongStepEntity? step) onStep,
  }) {
    _steps = _forHands(
      [
        for (final step in PlayAlongStepModel.fromScore(
          song.score,
          parts: parts,
        ))
          if (until == null || step.quarters < until) step,
      ],
      hands,
    );
    _hands = hands;
    _next = _steps.indexWhere((step) => step.quarters >= from);
    if (_next < 0) {
      _next = _steps.length;
    }
    _struck.clear();
    _onStep = onStep;
    onStep(_steps.elementAtOrNull(_next));
  }

  @override
  void notePlayed(int note) {
    final step = _steps.elementAtOrNull(_next);
    if (step == null || !step.notes.contains(note)) {
      return;
    }
    _struck.add(note);
    final done = switch (_hands) {
      PlayAlongHandsEnum.both => _struck.length == step.notes.length,
      PlayAlongHandsEnum.either => [step.right, step.left].any(
        (hand) => hand.isNotEmpty && _struck.containsAll(hand),
      ),
      PlayAlongHandsEnum.right ||
      PlayAlongHandsEnum.left => _struck.length == step.notes.length,
    };
    if (!done) {
      return;
    }
    _next++;
    _struck.clear();
    _onStep?.call(_steps.elementAtOrNull(_next));
  }

  static List<PlayAlongStepEntity> _forHands(
    List<PlayAlongStepEntity> steps,
    PlayAlongHandsEnum hands,
  ) => switch (hands) {
    PlayAlongHandsEnum.both || PlayAlongHandsEnum.either => steps,
    PlayAlongHandsEnum.right || PlayAlongHandsEnum.left => [
      for (final step in steps)
        if (_hand(step, hands).isNotEmpty)
          PlayAlongStepEntity(
            quarters: step.quarters,
            notes: _hand(step, hands),
            fingers: step.fingers,
          ),
    ],
  };

  static Set<int> _hand(PlayAlongStepEntity step, PlayAlongHandsEnum hands) =>
      hands == PlayAlongHandsEnum.right ? step.right : step.left;

  @override
  void stop() {
    _steps = const [];
    _next = 0;
    _struck.clear();
    _onStep = null;
  }

  @override
  List<PlayAlongNoteEntity> notesOf(
    SongEntity song, {
    required Set<String> parts,
  }) => PlayAlongNoteModel.fromScore(song.score, parts: parts);
}
