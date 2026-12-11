import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/heard_pitch_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/instrument_view/instrument_view_enum.dart';
import 'package:vaibe_piano/src/external/repositories/sheet_writing_repository_impl.dart';

import '../../../fakes/fake_repositories.dart';

import 'package:vaibe_piano/src/ui/blank_sheet/controllers/blank_sheet_controller.dart';
import 'package:vaibe_piano/src/ui/blank_sheet/controllers/blank_sheet_cursor_store.dart';
import 'package:vaibe_piano/src/ui/blank_sheet/controllers/blank_sheet_store.dart';

void main() {
  late BlankSheetStore store;
  late BlankSheetCursorStore cursor;
  late BlankSheetController controller;
  late FakeSessionExportRepository exports;

  // At 120 BPM a quarter note lasts half a second.
  const quarter = Duration(milliseconds: 500);

  setUp(() {
    store = BlankSheetStore();
    cursor = BlankSheetCursorStore();
    exports = FakeSessionExportRepository();
    controller = BlankSheetController(
      const SheetWritingRepositoryImpl(),
      exports,
      store: store,
      cursor: cursor,
      scoreView: ScoreViewController(
        store: ScoreViewStore(),
        playback: ScorePlaybackStore(),
      ),
    )..open(InstrumentViewEnum.violin, bpm: 120, beatsPerBar: 4);
  });

  List<ScoreElementEntity> written() => [
    for (final bar in store.score!.staves.single.measures) ...bar,
  ];

  HeardPitchEntity pitch(double midi) => HeardPitchEntity(
    frequency: 440 * math.pow(2, (midi - 69) / 12).toDouble(),
    note: midi.round(),
    cents: 0,
  );

  test('given a blank sheet '
      'when nothing is played '
      'then the cursor stands at the start and the clock is off', () {
    controller.advance(quarter);

    expect(store.running, isFalse);
    expect(cursor.quarters, 0);
    expect(written(), isEmpty);
  });

  test('given a blank sheet '
      'when a note is held a quarter, then let go '
      'then the clock runs and the note is written on the next frame', () {
    controller.noteOn(69);
    expect(store.running, isTrue);

    controller
      ..advance(quarter)
      ..noteOff(69);
    expect(written(), isEmpty);

    controller.advance(const Duration(milliseconds: 16));
    expect(written().single.type, 'quarter');
    expect(written().single.notes.single.step, 5);
  });

  test('given a note played '
      'when more than two bars pass in silence '
      'then the clock stops, and the next note goes on after the last', () {
    controller
      ..noteOn(69)
      ..advance(quarter)
      ..noteOff(69);
    for (var i = 0; i < 20; i++) {
      controller.advance(quarter);
    }
    expect(store.running, isFalse);

    controller.noteOn(71);

    expect(store.running, isTrue);
    expect(cursor.quarters, 1);
  });

  test('given the sheet running '
      'when the same pitch sounds twice within a moment '
      'then it is drawn once', () {
    controller
      ..noteOn(69)
      ..sounding([pitch(69)])
      ..sounding([pitch(69)]);

    expect(store.traces.traces.single.points, hasLength(1));
    expect(store.traces.traces.single.dots, isTrue);
  });

  test('given notes and dots turned off '
      'when a note is played with its pitch '
      'then nothing is written or drawn', () {
    controller
      ..setOptions(notes: false, dots: false)
      ..noteOn(69)
      ..sounding([pitch(69)])
      ..advance(quarter)
      ..noteOff(69)
      ..advance(quarter);

    expect(written(), isEmpty);
    expect(store.traces.traces, isEmpty);
  });

  test('given a blank sheet not begun '
      'when the tempo changes '
      'then it takes it, but not once begun', () {
    controller.setTempo(bpm: 60, beatsPerBar: 3);
    expect((store.bpm, store.beatsPerBar), (60, 3));

    controller
      ..noteOn(69)
      ..setTempo(bpm: 90, beatsPerBar: 4);
    expect(store.bpm, 60);
  });

  test('given notes on the sheet '
      'when cleared '
      'then it is blank again and the clock off', () {
    controller
      ..noteOn(69)
      ..advance(quarter)
      ..noteOff(69)
      ..advance(quarter)
      ..clear();

    expect(written(), isEmpty);
    expect(store.started, isFalse);
    expect(store.running, isFalse);
  });

  test(
    'given a note played while the microphone heard two pitches '
    'when exported '
    'then the session holds the note and the reading, and the path shows',
    () async {
      controller
        ..noteOn(59)
        ..heard([pitch(59), pitch(71)])
        ..advance(quarter)
        ..noteOff(59);

      await controller.export();

      final session = exports.exported.single;
      expect(session.notes.single.note, 59);
      expect(session.heard.single.$2.map((p) => p.note), [59, 71]);
      expect(session.description, contains('120 BPM'));
      expect(store.exported, '/home/exports/session.txt');
    },
  );

  test('given a session exported '
      'when the sheet is cleared '
      'then what was played and the path are gone', () async {
    controller
      ..noteOn(69)
      ..heard([pitch(69)])
      ..noteOff(69);
    await controller.export();

    controller.clear();

    expect(store.played, isEmpty);
    expect(store.heard, isEmpty);
    expect(store.exported, isNull);
  });

  test(
    'given a note held '
    'when the sheet is paused '
    'then the note is written, the clock stops and new notes are ignored',
    () {
      controller
        ..noteOn(69)
        ..advance(quarter)
        ..togglePause();

      expect(store.paused, isTrue);
      expect(store.running, isFalse);
      expect(written().single.notes.single.step, 5);

      controller
        ..noteOn(71)
        ..heard([pitch(71)])
        ..advance(quarter);
      expect(store.running, isFalse);
      expect(store.struck, isEmpty);
      expect(store.heard, isEmpty);
    },
  );

  test('given a paused sheet '
      'when it goes on and a note is played '
      'then the cursor runs again after the last note', () {
    controller
      ..noteOn(69)
      ..advance(quarter)
      ..togglePause()
      ..togglePause()
      ..noteOn(71);

    expect(store.paused, isFalse);
    expect(store.running, isTrue);
    expect(cursor.quarters, 1);
  });
}
