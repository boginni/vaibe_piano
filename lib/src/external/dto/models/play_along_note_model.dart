import 'dart:math' as math;

import 'package:sheet_music/sheet_music.dart';

import '../../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../../domain/dto/entities/play_along/play_along_note_entity.dart';
import 'play_along_step_model.dart';
import '../../../domain/dto/entities/play_along/records/note_start_record.dart';

class PlayAlongNoteModel extends PlayAlongNoteEntity {
  const PlayAlongNoteModel({
    required super.part,
    required super.note,
    required super.start,
    required super.end,
    super.right,
    super.left,
    super.percussion,
  });

  static List<PlayAlongNoteModel> fromScore(
    ScoreEntity score, {
    required Set<String> parts,
  }) {
    final songNotes = <PlayAlongNoteModel>[];

    final handsOf = PlayAlongStepModel.staffHands(score);

    for (var i = 0; i < score.staves.length; i++) {
      final staff = score.staves[i];

      if (parts.contains(staff.part) == false) {
        continue;
      }

      final hands = handsOf[i];

      final percussion = staff.clef == ClefEnum.percussion;

      final held = <int, int>{};

      for (final measure in staff.measures) {
        for (final element in measure) {
          if (element.rest) {
            continue;
          }

          for (final scoreNote in element.notes) {
            final note = PlayAlongStepModel.midi(scoreNote, staff.clef);
            final tiedTo = scoreNote.tiedFromBefore ? held[note] : null;

            if (tiedTo != null) {
              final tiedNote = songNotes[tiedTo];

              songNotes[tiedTo] = PlayAlongNoteModel(
                part: staff.part,
                note: note,
                start: tiedNote.start,
                end: element.end,
                right: hands.right,
                left: hands.left,
                percussion: percussion,
              );
            } else {
              songNotes.add(
                PlayAlongNoteModel(
                  part: staff.part,
                  note: note,
                  start: element.start,
                  end: element.end,
                  right: hands.right,
                  left: hands.left,
                  percussion: percussion,
                ),
              );
            }

            if (scoreNote.tiesForward) {
              held[note] = tiedTo ?? songNotes.length - 1;
            } else {
              held.remove(note);
            }
          }
        }
      }
    }

    return songNotes..sort((a, b) => a.start.compareTo(b.start));
  }

  /// When each note ends, by when it starts and its key.
  /// A key struck again must be let go before: its note ends there at most.
  static Map<NoteStartRecord, double> endsByNote(
    List<PlayAlongNoteEntity> notes,
    PlayAlongHandsEnum hands,
  ) {
    final ends = <NoteStartRecord, double>{};

    final nextStarts = <int, double>{};

    for (final note in notes.reversed) {
      final isOtherHand =
          (hands == PlayAlongHandsEnum.right && note.right == false) ||
          (hands == PlayAlongHandsEnum.left && note.left == false);

      if (isOtherHand) {
        continue;
      }

      final noteStart = NoteStartRecord(start: note.start, note: note.note);
      final nextStart = nextStarts[note.note];
      final isCutByNext = nextStart != null && nextStart > note.start + 1e-6;

      ends[noteStart] = math.max(
        ends[noteStart] ?? 0,
        isCutByNext ? math.min(note.end, nextStart) : note.end,
      );

      nextStarts[note.note] = note.start;
    }

    return ends;
  }
}
