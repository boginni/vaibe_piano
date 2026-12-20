import '../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../domain/dto/entities/play_along/play_along_step_entity.dart';
import '../dto/models/held_note_model.dart';
import '../../domain/dto/entities/play_along/records/note_start_record.dart';

class PlayAlongProgressStore {
  List<PlayAlongStepEntity> steps = const [];
  PlayAlongHandsEnum hands = PlayAlongHandsEnum.both;
  void Function(PlayAlongStepEntity? step)? onStep;

  int waitedStep = 0;
  final Set<int> struckNotes = {};

  final Set<NoteStartRecord> judgedNotes = {};

  int firstUnjudgedStep = 0;

  int firstDueStep = 0;

  Map<NoteStartRecord, double> noteEnds = const {};

  final Map<int, HeldNoteModel> heldNotes = {};
  final Set<int> notesHeldByPedal = {};
  bool isPedalDown = false;

  int restruckNotes = 0;

  double endOf(NoteStartRecord note) => noteEnds[note] ?? note.start;

  bool isJudged(PlayAlongStepEntity step) => step.notes.every(
    (note) =>
        judgedNotes.contains(NoteStartRecord(start: step.quarters, note: note)),
  );
}
