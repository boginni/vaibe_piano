import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/domain/dto/entities/blank_sheet/played_note_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/instrument_view/instrument_view_enum.dart';
import 'package:vaibe_piano/src/external/factories/sheet_writing_factory_impl.dart';

void main() {
  const sheetWritingFactory = SheetWritingFactoryImpl();
  final violin = sheetWritingFactory.blank(
    InstrumentViewEnum.violin,
    beatsPerBar: 4,
  );
  final piano = sheetWritingFactory.blank(
    InstrumentViewEnum.piano,
    beatsPerBar: 4,
  );

  PlayedNoteEntity played(int note, double start, double end) =>
      PlayedNoteEntity(note: note, start: start, end: end);

  List<ScoreElementEntity> elements(ScoreEntity score, [int staff = 0]) => [
    for (final bar in score.staves[staff].measures) ...bar,
  ];

  String describe(ScoreElementEntity e) =>
      '${e.start} ${e.type}${'.' * e.dots} '
      '${e.notes.map((n) => '${n.step}/${n.octave}${n.accidental} ${n.tie.name}').join(',')}';

  test('given each instrument '
      'when a blank sheet is made '
      'then it has its clefs and no notes', () {
    expect(piano.staves.map((s) => s.clef), [ClefEnum.treble, ClefEnum.bass]);
    expect(piano.groups, [
      [0, 1],
    ]);
    expect(violin.staves.single.clef, ClefEnum.treble);
    expect(
      sheetWritingFactory
          .blank(InstrumentViewEnum.viola, beatsPerBar: 3)
          .staves
          .single
          .clef,
      ClefEnum.alto,
    );
    expect(elements(violin), isEmpty);
  });

  test('given a note played a little off the beat '
      'when written to sixteenths '
      'then it starts and ends on the grid', () {
    final score = sheetWritingFactory.write(violin, [
      played(60, 0.1, 0.6),
    ], grid: 0.25);

    expect(elements(score).map(describe), ['0.0 eighth 0/4 none']);
  });

  test('given a note held across the bar line '
      'when written '
      'then it is two notes tied over it', () {
    final score = sheetWritingFactory.write(violin, [
      played(62, 3, 5),
    ], grid: 0.25);

    expect(elements(score).map(describe), [
      '3.0 quarter 1/4 start',
      '4.0 quarter 1/4 stop',
    ]);
    expect(score.bars, 2);
  });

  test('given a note a quarter and a sixteenth long '
      'when written '
      'then it is a quarter tied to a sixteenth', () {
    final score = sheetWritingFactory.write(violin, [
      played(64, 0, 1.25),
    ], grid: 0.25);

    expect(elements(score).map(describe), [
      '0.0 quarter 2/4 start',
      '1.0 16th 2/4 stop',
    ]);
  });

  test('given C sharp, then C, in the same bar '
      'when written '
      'then the first has a sharp and the second a natural', () {
    var score = sheetWritingFactory.write(violin, [
      played(61, 0, 1),
    ], grid: 0.25);
    score = sheetWritingFactory.write(score, [played(60, 1, 2)], grid: 0.25);

    expect(elements(score).map(describe), [
      '0.0 quarter 0/4# none',
      '1.0 quarter 0/4n none',
    ]);
  });

  test('given a chord on the piano across middle C '
      'when written '
      'then each note goes on its staff', () {
    final score = sheetWritingFactory.write(piano, [
      played(48, 0, 2),
      played(64, 0, 2),
      played(67, 0, 2),
    ], grid: 0.25);

    expect(elements(score, 0).single.notes.map((n) => n.step), [2, 4]);
    expect(elements(score, 1).single.notes.single.octave, 3);
  });

  test('given a note still held when the next is struck '
      'when written '
      'then it ends where the next starts', () {
    final score = sheetWritingFactory.write(
      violin,
      [played(60, 0, 2)],
      grid: 0.25,
      laterNotes: [played(62, 1, 1)],
    );

    expect(elements(score).map(describe), ['0.0 quarter 0/4 none']);
  });

  test('given a score of one bar '
      'when made to hold four '
      'then it has four, and more is never fewer', () {
    expect(sheetWritingFactory.withBars(violin, 4).bars, 4);
    expect(
      sheetWritingFactory
          .withBars(sheetWritingFactory.withBars(violin, 4), 2)
          .bars,
      4,
    );
  });
}
