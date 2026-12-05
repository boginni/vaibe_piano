import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/domain/failures/song_failure.dart';
import 'package:vaibe_piano/src/external/repositories/play_along_repository_impl.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_controller.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_cursor_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_view_store.dart';

import '../../../fakes/fake_repositories.dart';
import '../../../fixtures/song_fixture.dart';

void main() {
  late FakeSongRepository songs;
  late PlayAlongStore store;
  late PlayAlongCursorStore cursor;
  late PlayAlongViewStore view;
  late ScoreViewStore sheet;
  late PlayAlongController controller;

  setUp(() {
    songs = FakeSongRepository()..song = Result.success(songFixture());
    store = PlayAlongStore();
    cursor = PlayAlongCursorStore();
    view = PlayAlongViewStore();
    sheet = ScoreViewStore();
    controller = PlayAlongController(
      songs,
      PlayAlongRepositoryImpl(),
      store: store,
      cursor: cursor,
      viewStore: view,
      scoreView: ScoreViewController(
        store: sheet,
        playback: ScorePlaybackStore(),
      ),
    );
  });

  PlayAlongStoreReadyState ready() => store.state as PlayAlongStoreReadyState;

  test(
    'given a song '
    'when it loads '
    'then its piano part waits on its first notes',
    () async {
      await controller.load('/songs/sheet.json');

      expect(ready().parts, {'piano'});
      expect(ready().expectedNotes, {60, 48});
      expect(cursor.playing, isTrue);
      expect(cursor.until, 0);
    },
  );

  test(
    'given the right notes played '
    'when time passes '
    'then the cursor runs at the tempo and stops at the next step',
    () async {
      await controller.load('/songs/sheet.json');
      controller
        ..notePlayed(60)
        ..notePlayed(48);

      expect(ready().expectedNotes, {62});
      controller.advance(const Duration(milliseconds: 250));
      expect(cursor.quarters, closeTo(0.5, 1e-9));

      controller.advance(const Duration(seconds: 5));
      expect(cursor.quarters, 1);
      expect(cursor.moving, isFalse);
    },
  );

  test(
    'given the cursor still on its way '
    'when the next step is played too '
    'then it jumps to that step instead of lagging behind',
    () async {
      await controller.load('/songs/sheet.json');
      controller
        ..notePlayed(60)
        ..notePlayed(48)
        ..notePlayed(62);

      expect(cursor.quarters, 1);
      expect(cursor.until, 2);
      expect(ready().expectedNotes, {64, 67});
    },
  );

  test(
    'given every step played '
    'when the last note is struck '
    'then the song is finished and the cursor runs to the end',
    () async {
      await controller.load('/songs/sheet.json');
      for (final note in [60, 48, 62, 64, 67, 43]) {
        controller.notePlayed(note);
      }

      expect(ready().finished, isTrue);
      expect(cursor.until, 8);
    },
  );

  test(
    'given a song playing '
    'when the sheet is tapped one second in '
    'then it waits on the first step from there',
    () async {
      await controller.load('/songs/sheet.json');

      controller.seek(const Duration(seconds: 1));

      expect(cursor.quarters, 2);
      expect(ready().expectedNotes, {64, 67});
    },
  );

  test(
    'given the piano part turned off '
    'when notes are struck '
    'then nothing is waited for',
    () async {
      await controller.load('/songs/sheet.json');

      controller.togglePart('piano');

      expect(ready().parts, isEmpty);
      expect(ready().finished, isTrue);
    },
  );

  test(
    'given a file that cannot be read '
    'when it loads '
    'then the failure is shown and raised',
    () async {
      songs.song = const Result.failure(
        SongLoadFailure('/songs/bad.json', 'bad', StackTrace.empty),
      );

      await expectLater(
        controller.load('/songs/bad.json'),
        throwsA(isA<Object>()),
      );
      expect(store.state, isA<PlayAlongStoreFailureState>());
    },
  );

  test(
    'given a song open '
    'when it is closed '
    'then notes no longer move it',
    () async {
      await controller.load('/songs/sheet.json');

      controller
        ..close()
        ..notePlayed(60)
        ..notePlayed(48);

      expect(store.state, isA<PlayAlongStoreClosedState>());
      expect(cursor.playing, isFalse);
    },
  );

  test(
    'given names in the app language '
    'when note names are turned on '
    'then the sheet writes the letters, then do re mi',
    () async {
      controller.init(
        letterNames: const ['C', 'D', 'E', 'F', 'G', 'A', 'B'],
        solfegeNames: const ['Dó', 'Ré', 'Mi', 'Fá', 'Sol', 'Lá', 'Si'],
      );
      await controller.load('/songs/sheet.json');
      expect(sheet.options.noteNames, isNull);

      controller.setNoteNames(true);
      expect(sheet.options.noteNames?.first, 'C');

      controller.setNaming(NoteNaming.solfege);
      expect(sheet.options.noteNames?.first, 'Dó');
    },
  );

  test(
    'given note names on '
    'when another song loads '
    'then its sheet writes them too',
    () async {
      controller.setNoteNames(true);

      await controller.load('/songs/sheet.json');

      expect(sheet.options.noteNames, hasLength(7));
      expect(view.state.noteNames, isTrue);
    },
  );

  test(
    'given a song open '
    'when the sheet is zoomed in, out and reset '
    'then its staff space follows, within the zoom steps',
    () async {
      await controller.load('/songs/sheet.json');
      expect(sheet.options.staffSpace, 10);

      controller.zoomIn();
      expect(sheet.options.staffSpace, 12.5);

      for (var i = 0; i < 20; i++) {
        controller.zoomOut();
      }
      expect(sheet.options.staffSpace, 6);
      expect(view.state.canZoomOut, isFalse);

      controller.resetZoom();
      expect(sheet.options.staffSpace, 10);
    },
  );

  // Like the app: a frame at a time.
  void run(int milliseconds) {
    for (var t = 0; t < milliseconds; t += 10) {
      controller.advance(const Duration(milliseconds: 10));
    }
  }

  Set<String> sounds(List<MidiEvent> events) => {
    for (final e in events)
      switch (e) {
        NoteOn(:final note) => '+$note',
        NoteOff(:final note) => '-$note',
        _ => '?',
      },
  };

  test(
    'given a song open '
    'when it is listened to '
    'then each note plays as the cursor reaches it and stops at its end',
    () async {
      await controller.load('/songs/sheet.json');
      controller.listen();

      expect(ready().expectedNotes, isEmpty);
      // 120 BPM: a quarter note every half second.
      expect(sounds(controller.advance(const Duration(milliseconds: 250))), {
        '+60',
        '+48',
      });
      expect(sounds(controller.advance(const Duration(milliseconds: 500))), {
        '-60',
        '+62',
      });
      expect(sounds(controller.advance(const Duration(milliseconds: 500))), {
        '-62',
        '+64',
        '+67',
      });
      expect(sounds(controller.advance(const Duration(seconds: 1))), {
        '-48',
        '+43',
      });
    },
  );

  test(
    'given notes sounding '
    'when listening stops '
    'then they are let go and the song waits from the cursor',
    () async {
      await controller.load('/songs/sheet.json');
      controller.listen();
      run(1250);

      expect(sounds(controller.stopListening()), {'-48', '-64', '-67'});
      expect(ready().listening, isFalse);
      expect(ready().expectedNotes, {43});
    },
  );

  test(
    'given listening '
    'when the sheet is tapped further back '
    'then what sounds is let go and it plays on from there',
    () async {
      await controller.load('/songs/sheet.json');
      controller.listen();
      run(1250);

      controller.seek(Duration.zero);

      final events = controller.advance(const Duration(milliseconds: 100));
      expect(sounds(events), {'-64', '-67', '+60', '-48', '+48'});
      expect(
        events.indexWhere((e) => e is NoteOff && e.note == 48),
        lessThan(events.indexWhere((e) => e is NoteOn && e.note == 48)),
      );
      expect(ready().listening, isTrue);
    },
  );

  test(
    'given listening '
    'when the song ends '
    'then every note is let go and it waits on the first step again',
    () async {
      await controller.load('/songs/sheet.json');
      controller
        ..listen()
        ..advance(const Duration(milliseconds: 2500));

      expect(sounds(controller.advance(const Duration(seconds: 2))), {
        '-60',
        '-48',
        '-62',
        '-64',
        '-67',
        '-43',
      });
      expect(ready().listening, isFalse);
      expect(ready().expectedNotes, {60, 48});
    },
  );
}
