import 'package:sheet_music/sheet_music.dart';

import '../../../domain/dto/entities/play_along_step_entity.dart';

class PlayAlongStepModel extends PlayAlongStepEntity {
  const PlayAlongStepModel({required super.quarters, required super.notes});

  static const _semitones = [0, 2, 4, 5, 7, 9, 11];

  // The notes struck on the staves of `parts`, one step per onset. A note
  // tied from before is held, not struck, so it isn't waited for.
  static List<PlayAlongStepModel> fromScore(
    ScoreEntity score, {
    required Set<String> parts,
  }) {
    final onsets = <double, Set<int>>{};
    for (final staff in score.staves) {
      if (!parts.contains(staff.part) || staff.clef == ClefEntity.percussion) {
        continue;
      }
      for (final measure in staff.measures) {
        for (final element in measure) {
          if (element.rest) {
            continue;
          }
          for (final note in element.notes) {
            if (!note.tiedFromBefore) {
              (onsets[element.start] ??= {}).add(midi(note, staff.clef));
            }
          }
        }
      }
    }
    final starts = onsets.keys.toList()..sort();
    return [
      for (final start in starts)
        PlayAlongStepModel(quarters: start, notes: onsets[start]!),
    ];
  }

  // The sounding pitch: a bass8vb staff is written an octave up.
  static int midi(ScoreNoteEntity note, ClefEntity clef) =>
      (note.octave + 1) * 12 +
      _semitones[note.step] +
      note.alter -
      (clef == ClefEntity.bass8vb ? 12 : 0);
}
