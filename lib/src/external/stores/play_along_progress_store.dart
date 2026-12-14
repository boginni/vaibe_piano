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

  /// Live: the notes judged, by when they start and their key.
  final Set<NoteStartRecord> judgedNotes = {};

  /// Every step before this one is judged.
  int firstUnjudgedStep = 0;

  /// The first step whose window hasn't gone by. Those before it, from
  /// firstUnjudgedStep on, have notes that still last and can be played late.
  int firstDueStep = 0;

  Map<NoteStartRecord, double> noteEnds = const {};

  final Map<int, HeldNoteModel> heldNotes = {};
  final Set<int> notesHeldByPedal = {};
  bool isPedalDown = false;

  /// The notes the pedal held until their key was struck again, not scored yet.
  int restruckNotes = 0;

  double endOf(NoteStartRecord note) => noteEnds[note] ?? note.start;

  bool isJudged(PlayAlongStepEntity step) => step.notes.every(
    (note) =>
        judgedNotes.contains(NoteStartRecord(start: step.quarters, note: note)),
  );
}
