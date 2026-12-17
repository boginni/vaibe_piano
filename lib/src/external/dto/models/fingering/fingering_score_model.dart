import 'package:sheet_music/sheet_music.dart';

import '../../../../domain/dto/entities/play_along/song_entity.dart';

/// A score with a finger written on the notes that have one.
class FingeringScoreModel {
  const FingeringScoreModel(this.score, this.fingers);

  final ScoreEntity score;
  final Map<String, String> fingers;

  static String key(int staff, double quarters, ScoreNoteEntity note) =>
      '$staff:${quarters.toStringAsFixed(4)}:${writtenPitch(note)}';

  static int writtenPitch(ScoreNoteEntity note) =>
      (note.octave + 1) * 12 +
      const [0, 2, 4, 5, 7, 9, 11][note.step] +
      note.alter;

  static SongEntity applyToSong(SongEntity song, Map<String, String> fingers) =>
      SongEntity(
        title: song.title,
        score: FingeringScoreModel(song.score, fingers).toScore(),
        timing: song.timing,
        programs: song.programs,
      );

  ScoreEntity toScore() => ScoreEntity(
    sharps: score.sharps,
    beatsPerBar: score.beatsPerBar,
    bars: score.bars,
    groups: score.groups,
    staves: [
      for (var i = 0; i < score.staves.length; i++)
        ScoreStaffEntity(
          part: score.staves[i].part,
          name: score.staves[i].name,
          abbreviation: score.staves[i].abbreviation,
          clef: score.staves[i].clef,
          measures: [
            for (final bar in score.staves[i].measures)
              [
                for (final element in bar)
                  ScoreElementEntity(
                    start: element.start,
                    offset: element.offset,
                    duration: element.duration,
                    type: element.type,
                    dots: element.dots,
                    rest: element.rest,
                    notes: [
                      for (final note in element.notes)
                        note.withFingering(
                          fingers[key(i, element.start, note)],
                        ),
                    ],
                  ),
              ],
          ],
        ),
    ],
  );
}
