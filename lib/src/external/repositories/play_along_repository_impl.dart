import '../../domain/dto/entities/play_along_note_entity.dart';
import '../../domain/dto/entities/play_along_step_entity.dart';
import '../../domain/dto/entities/song_entity.dart';
import '../../domain/repositories/play_along_repository.dart';
import '../dto/models/play_along_note_model.dart';
import '../dto/models/play_along_step_model.dart';

// Waits on each step until every one of its notes is struck. Wrong notes are
// let go; a note held from before has to be struck again.
class PlayAlongRepositoryImpl implements PlayAlongRepository {
  List<PlayAlongStepEntity> _steps = const [];
  int _next = 0;
  final Set<int> _struck = {};
  void Function(PlayAlongStepEntity? step)? _onStep;

  @override
  void start(
    SongEntity song, {
    required Set<String> parts,
    required double from,
    required void Function(PlayAlongStepEntity? step) onStep,
  }) {
    _steps = PlayAlongStepModel.fromScore(song.score, parts: parts);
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
    if (_struck.length < step.notes.length) {
      return;
    }
    _next++;
    _struck.clear();
    _onStep?.call(_steps.elementAtOrNull(_next));
  }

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
