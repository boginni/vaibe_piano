import 'dart:math' as math;

import 'package:sheet_music/sheet_music.dart';

import '../../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../../domain/dto/entities/play_along/play_along_note_entity.dart';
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

  // When each note ends, by when it starts and its key.
  // A key struck again must be let go before: its note ends there at most.
  static Map<(double, int), double> endsByNote(
    List<PlayAlongNoteEntity> notes,
    PlayAlongHandsEnum hands,
  ) {
    final ends = <(double, int), double>{};
    final next = <int, double>{};
    for (final n in notes.reversed) {
      if ((hands == PlayAlongHandsEnum.right && !n.right) ||
          (hands == PlayAlongHandsEnum.left && !n.left)) {
        continue;
      }
      final key = (n.start, n.note);
      final again = next[n.note];
      ends[key] = math.max(
        ends[key] ?? 0,
        again != null && again > n.start + 1e-6
            ? math.min(n.end, again)
            : n.end,
      );
      next[n.note] = n.start;
    }
    return ends;
  }
}
