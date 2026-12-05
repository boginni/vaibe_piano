import 'package:sheet_music/sheet_music.dart';

import '../../../domain/dto/entities/play_along_step_entity.dart';

class PlayAlongStepModel extends PlayAlongStepEntity {
  const PlayAlongStepModel({
    required super.quarters,
    required super.notes,
    super.right,
    super.left,
    super.fingers,
  });

  static const _semitones = [0, 2, 4, 5, 7, 9, 11];

  // The notes struck on the staves of `parts`, one step per onset. A note
  // tied from before is held, not struck, so it isn't waited for.
  static List<PlayAlongStepModel> fromScore(
    ScoreEntity score, {
    required Set<String> parts,
  }) {
    // Per onset, the notes of each hand: right (0) and left (1).
    final onsets = <double, List<Set<int>>>{};
    final fingers = <double, Map<int, String>>{};
    final handsOf = staffHands(score);
    for (final (index, staff) in score.staves.indexed) {
      if (!parts.contains(staff.part) || staff.clef == ClefEntity.percussion) {
        continue;
      }
      final (right, left) = handsOf[index];
      final hands = [if (right) 0, if (left) 1];
      for (final measure in staff.measures) {
        for (final element in measure) {
          if (element.rest) {
            continue;
          }
          for (final note in element.notes) {
            if (!note.tiedFromBefore) {
              if (note.fingering case final finger?) {
                (fingers[element.start] ??= {})[midi(note, staff.clef)] =
                    finger;
              }
              for (final hand in hands) {
                (onsets[element.start] ??= [{}, {}])[hand].add(
                  midi(note, staff.clef),
                );
              }
            }
          }
        }
      }
    }
    final starts = onsets.keys.toList()..sort();
    return [
      for (final start in starts)
        PlayAlongStepModel(
          quarters: start,
          notes: {...onsets[start]![0], ...onsets[start]![1]},
          right: onsets[start]![0],
          left: onsets[start]![1],
          fingers: fingers[start] ?? const {},
        ),
    ];
  }

  // Per staff, whether the right and the left hand play it: on a part of
  // two or more staves the top one is the right hand's and the others the
  // left's; a part of one staff is either hand's.
  static List<(bool, bool)> staffHands(ScoreEntity score) {
    final count = <String, int>{};
    for (final staff in score.staves) {
      count[staff.part] = (count[staff.part] ?? 0) + 1;
    }
    final seen = <String>{};
    return [
      for (final staff in score.staves)
        count[staff.part] == 1
            ? (true, true)
            : seen.add(staff.part)
            ? (true, false)
            : (false, true),
    ];
  }

  // The sounding pitch: a bass8vb staff is written an octave up.
  static int midi(ScoreNoteEntity note, ClefEntity clef) =>
      (note.octave + 1) * 12 +
      _semitones[note.step] +
      note.alter -
      (clef == ClefEntity.bass8vb ? 12 : 0);
}
