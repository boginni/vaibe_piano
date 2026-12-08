import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/external/dto/models/music_xml/music_xml_song_model.dart';
import 'package:vaibe_piano/src/external/dto/models/play_along_step_model.dart';

import '../../../../fixtures/music_xml_fixture.dart';

void main() {
  final song = MusicXmlSongModel.fromXml(
    musicXmlFixture(),
    fileName: 'Minuet_in_G.musicxml',
  );
  final score = song.score;
  List<ScoreElementEntity> bar(int staff, int index) =>
      score.staves[staff].measures[index];

  test(
    'given a MusicXML score '
    'when it is read '
    'then its title, key, bars, tempo and grand staff come through',
    () {
      expect(song.title, 'Minuet');
      expect(score.sharps, 1);
      expect(score.beatsPerBar, 3);
      expect(score.bars, 2);
      expect(song.timing.bpm, 90);
      expect(
        [for (final s in score.staves) s.clef],
        [
          ClefEnum.treble,
          ClefEnum.bass,
        ],
      );
      expect(score.groups, [
        [0, 1],
      ]);
      expect(song.partName('P1'), 'Piano');
    },
  );

  test(
    'given a one-beat pickup in 3/4 '
    'when it is read '
    'then it ends the first bar, after rests',
    () {
      final pickup = bar(0, 0);

      expect([for (final e in pickup) e.rest], [true, false]);
      expect(pickup.last.start, 2);
      expect(pickup.last.notes.single.step, 1);
    },
  );

  test(
    'given two voices on one staff '
    'when they are merged '
    'then the held note is tied into the chord above it',
    () {
      final right = bar(0, 1);

      expect([for (final e in right) e.start], [3, 4, 5]);
      expect([for (final e in right) e.notes.length], [2, 2, 1]);
      final held = [for (final e in right.take(2)) e.notes.first];
      expect([for (final n in held) (n.step, n.octave)], [(6, 4), (6, 4)]);
      expect([for (final n in held) n.tie], [TieEnum.start, TieEnum.stop]);
      expect(right[0].type, 'quarter');
    },
  );

  test(
    'given an F natural in G major '
    'when it is read '
    'then it shows its natural sign, and the grace note is left out',
    () {
      final f = bar(0, 1).last.notes.single;

      expect((f.step, f.alter, f.accidental), (3, 0, 'n'));
    },
  );

  test(
    'given a chord then a rest on the bass staff '
    'when it is read '
    'then both are drawn as written',
    () {
      final left = bar(1, 1);

      expect(
        [for (final n in left.first.notes) (n.step, n.octave)],
        [
          (4, 2),
          (1, 3),
        ],
      );
      expect(left.first.type, 'half');
      expect(left.last.rest, isTrue);
    },
  );

  test(
    'given the merged score '
    'when its steps are made '
    'then each note is waited for once, the tied half included',
    () {
      final steps = PlayAlongStepModel.fromScore(score, parts: {'P1'});

      expect([for (final s in steps) s.quarters], [2, 3, 4, 5]);
      expect(
        [for (final s in steps) s.notes],
        [
          {74},
          {72, 71, 43, 50},
          {74},
          {77},
        ],
      );
    },
  );

  test(
    'given a score without a title '
    'when it is read '
    'then the file name stands in',
    () {
      final untitled = MusicXmlSongModel.fromXml(
        musicXmlFixture(title: ''),
        fileName: 'Minuet_in_G.musicxml',
      );

      expect(untitled.title, 'Minuet in G');
    },
  );

  test('given a score part naming its MIDI program '
      'when it is read '
      'then the instrument carries it, counted from 0', () {
    final withProgram = MusicXmlSongModel.fromXml(
      musicXmlFixture().replaceFirst(
        '<part-abbreviation>Pno.</part-abbreviation>',
        [
          '<part-abbreviation>Pno.</part-abbreviation>',
          '<midi-instrument id="P1-I1">',
          '<midi-program>41</midi-program>',
          '</midi-instrument>',
        ].join(),
      ),
      fileName: 'x.musicxml',
    );

    expect(song.instruments.single.program, isNull);
    expect(withProgram.instruments.single.name, 'Piano');
    expect(withProgram.instruments.single.program, 40);
  });
}
