import 'drum_notation_model.dart';

import 'package:sheet_music/sheet_music.dart';

import '../../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../../domain/dto/entities/play_along/play_along_step_entity.dart';
import 'records/staff_hands_record.dart';

class PlayAlongStepModel extends PlayAlongStepEntity {
  const PlayAlongStepModel({
    required super.quarters,
    required super.notes,
    super.right,
    super.left,
    super.fingers,
  });

  static const _semitones = [0, 2, 4, 5, 7, 9, 11];

  static List<PlayAlongStepModel> fromScore(
    ScoreEntity score, {
    required Set<String> parts,
  }) {
    final onsets = <double, List<Set<int>>>{};

    final fingers = <double, Map<int, String>>{};
    final handsOf = staffHands(score);

    for (var i = 0; i < score.staves.length; i++) {
      final staff = score.staves[i];

      final isLeftOut =
          parts.contains(staff.part) == false ||
          staff.clef == ClefEnum.percussion;

      if (isLeftOut) {
        continue;
      }

      final hands = [if (handsOf[i].right) 0, if (handsOf[i].left) 1];

      for (final measure in staff.measures) {
        for (final element in measure) {
          if (element.rest) {
            continue;
          }

          for (final note in element.notes) {
            if (note.tiedFromBefore == false) {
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

  static List<PlayAlongStepEntity> ofHands(
    List<PlayAlongStepEntity> steps,
    PlayAlongHandsEnum hands,
  ) => switch (hands) {
    PlayAlongHandsEnum.both || PlayAlongHandsEnum.either => steps,
    PlayAlongHandsEnum.right => _ofOneHand(steps, (step) => step.right),
    PlayAlongHandsEnum.left => _ofOneHand(steps, (step) => step.left),
  };

  static List<PlayAlongStepEntity> _ofOneHand(
    List<PlayAlongStepEntity> steps,
    Set<int> Function(PlayAlongStepEntity step) notesOfHand,
  ) => [
    for (final step in steps)
      if (notesOfHand(step).isNotEmpty)
        PlayAlongStepEntity(
          quarters: step.quarters,
          notes: notesOfHand(step),
          fingers: step.fingers,
        ),
  ];

  static List<StaffHandsRecord> staffHands(ScoreEntity score) {
    final count = <String, int>{};

    for (final staff in score.staves) {
      count[staff.part] = (count[staff.part] ?? 0) + 1;
    }

    final seen = <String>{};

    return [
      for (final staff in score.staves)
        count[staff.part] == 1
            ? const StaffHandsRecord(right: true, left: true)
            : seen.add(staff.part)
            ? const StaffHandsRecord(right: true, left: false)
            : const StaffHandsRecord(right: false, left: true),
    ];
  }

  static int midi(ScoreNoteEntity note, ClefEnum clef) =>
      clef == ClefEnum.percussion
      ? DrumNotationModel(note).midiNote
      : (note.octave + 1) * 12 +
            _semitones[note.step] +
            note.alter -
            (clef == ClefEnum.bass8vb ? 12 : 0);
}
