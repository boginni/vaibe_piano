import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/external/dto/models/song_model.dart';

void main() {
  Map<String, dynamic> sheet({String? title}) => {
    'title': title,
    'timing': {'bpm': 96.0, 'beatsPerBar': 3, 'lead': 0.25, 'steady': true},
    'score': {
      'sharps': -1,
      'beatsPerBar': 3,
      'bars': 1,
      'groups': [
        {
          'staves': [0],
        },
      ],
      'staves': [
        {
          'part': 'violin',
          'name': 'Violin',
          'abbrev': 'Vln.',
          'clef': 'treble',
          'measures': [
            [
              {
                'o': 1.0,
                'd': 2.0,
                'type': 'half',
                'dots': 0,
                'rest': false,
                'notes': [
                  [6, 4, -1, 'b', ''],
                ],
              },
            ],
          ],
        },
      ],
    },
  };

  test(
    'given a sheet.json from music_transcriber '
    'when it is read '
    'then the song has its title, timing and score',
    () {
      final song = SongModel.fromSheetJson(
        sheet(title: 'Waltz'),
        fallbackTitle: 'sheet.json',
      );

      expect(song.title, 'Waltz');
      expect(song.timing.bpm, 96);
      expect(song.timing.lead, 0.25);
      expect(song.score.sharps, -1);
      expect(song.parts, ['violin']);
      final element = song.score.staves.single.measures.single.single;
      expect(element.start, 1);
      expect(element.notes.single.alter, -1);
      expect(element.notes.single.tie, TieEntity.none);
    },
  );

  test(
    'given a sheet without a title '
    'when it is read '
    'then the file name stands in',
    () {
      final song = SongModel.fromSheetJson(
        sheet(),
        fallbackTitle: 'sheet.json',
      );

      expect(song.title, 'sheet.json');
    },
  );
}
