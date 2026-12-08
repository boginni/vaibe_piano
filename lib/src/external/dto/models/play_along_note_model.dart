import 'package:sheet_music/sheet_music.dart';

import '../../../domain/dto/entities/play_along_note_entity.dart';
import 'play_along_step_model.dart';

class PlayAlongNoteModel extends PlayAlongNoteEntity {
  const PlayAlongNoteModel({
    required super.part,
    required super.note,
    required super.start,
    required super.end,
    super.right,
    super.left,
  });

  // The notes of `parts` as they sound, a tied note held through its ties,
  // in the order they start.
  static List<PlayAlongNoteModel> fromScore(
    ScoreEntity score, {
    required Set<String> parts,
  }) {
    final out = <PlayAlongNoteModel>[];
    final handsOf = PlayAlongStepModel.staffHands(score);
    for (final (index, staff) in score.staves.indexed) {
      if (!parts.contains(staff.part) || staff.clef == ClefEnum.percussion) {
        continue;
      }
      final (right, left) = handsOf[index];
      // Per pitch, the note its next tie continues.
      final held = <int, int>{};
      for (final measure in staff.measures) {
        for (final element in measure) {
          if (element.rest) {
            continue;
          }
          for (final n in element.notes) {
            final note = PlayAlongStepModel.midi(n, staff.clef);
            final tiedTo = n.tiedFromBefore ? held[note] : null;
            if (tiedTo != null) {
              final from = out[tiedTo];
              out[tiedTo] = PlayAlongNoteModel(
                part: staff.part,
                note: note,
                start: from.start,
                end: element.end,
                right: right,
                left: left,
              );
            } else {
              out.add(
                PlayAlongNoteModel(
                  part: staff.part,
                  note: note,
                  start: element.start,
                  end: element.end,
                  right: right,
                  left: left,
                ),
              );
            }
            if (n.tiesForward) {
              held[note] = tiedTo ?? out.length - 1;
            } else {
              held.remove(note);
            }
          }
        }
      }
    }
    return out..sort((a, b) => a.start.compareTo(b.start));
  }
}
