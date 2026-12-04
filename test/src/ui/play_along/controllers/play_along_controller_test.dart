import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/domain/failures/song_failure.dart';
import 'package:vaibe_piano/src/external/repositories/play_along_repository_impl.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_controller.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_cursor_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_store.dart';

import '../../../fakes/fake_repositories.dart';
import '../../../fixtures/song_fixture.dart';

void main() {
  late FakeSongRepository songs;
  late PlayAlongStore store;
  late PlayAlongCursorStore cursor;
  late PlayAlongController controller;

  setUp(() {
    songs = FakeSongRepository()..song = Result.success(songFixture());
    store = PlayAlongStore();
    cursor = PlayAlongCursorStore();
    controller = PlayAlongController(
      songs,
      PlayAlongRepositoryImpl(),
      store: store,
      cursor: cursor,
      scoreView: ScoreViewController(
        store: ScoreViewStore(),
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
}
