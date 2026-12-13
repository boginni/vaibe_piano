import 'package:sheet_music/sheet_music.dart';

import '../../../../domain/dto/entities/play_along/song_entity.dart';

abstract final class FingeringScoreModel {
  static String key(int staff, double quarters, ScoreNoteEntity note) =>
      '$staff:${quarters.toStringAsFixed(4)}:${writtenPitch(note)}';

  static int writtenPitch(ScoreNoteEntity note) =>
      (note.octave + 1) * 12 +
      const [0, 2, 4, 5, 7, 9, 11][note.step] +
      note.alter;

  static SongEntity applyToSong(SongEntity song, Map<String, String> fingers) =>
      SongEntity(
        title: song.title,
        score: apply(song.score, fingers),
        timing: song.timing,
        programs: song.programs,
      );

  static ScoreEntity apply(ScoreEntity score, Map<String, String> fingers) =>
      ScoreEntity(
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
                    for (final el in bar)
                      ScoreElementEntity(
                        start: el.start,
                        offset: el.offset,
                        duration: el.duration,
                        type: el.type,
                        dots: el.dots,
                        rest: el.rest,
                        notes: [
                          for (final note in el.notes)
                            note.withFingering(
                              fingers[key(i, el.start, note)],
                            ),
                        ],
                      ),
                  ],
              ],
            ),
        ],
      );
}
