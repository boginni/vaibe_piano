import 'package:vaibe_piano/src/domain/dto/entities/play_along/note_hand_enum.dart';
import 'package:vaibe_piano/src/external/stores/play_along_progress_store.dart';
import 'package:vaibe_piano/src/domain/dto/entities/scoring/score_attempt_entity.dart';

import 'dart:math' as math;

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/heard_pitch_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/practice_mode_enum.dart';
import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/domain/dto/entities/settings/note_naming_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/song_place_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/fingering_request_mode_enum.dart';
import 'package:vaibe_piano/src/external/dto/models/fingering/fingering_score_model.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/song_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/play_along_hands_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/recent_song_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/selection_export_enum.dart';
import 'package:vaibe_piano/src/domain/failures/song_failure.dart';
import 'package:vaibe_piano/src/external/factories/play_along_notes_factory_impl.dart';
import 'package:vaibe_piano/src/external/repositories/play_along_repository_impl.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_controller.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_cursor_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_session_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_trace_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_recent_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_view_store.dart';

import '../../../fakes/fake_repositories.dart';
import '../../../fixtures/play_along_controller_fixture.dart';
import '../../../fixtures/song_fixture.dart';

import 'package:vaibe_piano/src/domain/dto/entities/play_along/song_event_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/records/note_start_record.dart';

const _frame = Duration(milliseconds: 10);

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeSongRepository songs;
  late PlayAlongStore store;
  late PlayAlongCursorStore cursor;
  late PlayAlongViewStore view;
  late PlayAlongRecentStore recent;
  late ScoreViewStore sheet;
  late PlayAlongTraceStore traces;
  late PlayAlongController controller;
  late FakeSelectionExportRepository exports;
  late FakeFingeringRepository fingerings;
  late FakeSongPlaceRepository places;
  late FakeSessionExportRepository sessions;

  setUp(() {
    songs = FakeSongRepository()..song = Result.success(songFixture());
    store = PlayAlongStore();
    cursor = PlayAlongCursorStore();
    view = PlayAlongViewStore();
    recent = PlayAlongRecentStore();
    sheet = ScoreViewStore();
    controller = playAlongControllerFixture(
      songs,
      PlayAlongRepositoryImpl(store: PlayAlongProgressStore()),
      const PlayAlongNotesFactoryImpl(),
      exports = FakeSelectionExportRepository(),
      fingerings = FakeFingeringRepository(),
      places = FakeSongPlaceRepository(),
      sessions = FakeSessionExportRepository(),
      store: store,
      cursor: cursor,
      viewStore: view,
      recentStore: recent,
      traces: traces = PlayAlongTraceStore(),
      session: PlayAlongSessionStore(),
      scoreView: ScoreViewController(
        store: sheet,
        playback: ScorePlaybackStore(),
      ),
    );
  });

  PlayAlongStoreSuccessState ready() =>
      store.state as PlayAlongStoreSuccessState;

  test(
    'given a song '
    'when it loads '
    'then its piano part waits on its first notes',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();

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
      await settle();
      await controller.notePlayed(60);
      await settle();
      await controller.notePlayed(48);
      await settle();

      expect(ready().expectedNotes, {62});
      controller.advance(const Duration(milliseconds: 250));
      await settle();
      expect(cursor.quarters, closeTo(0.5, 1e-9));

      controller.advance(const Duration(seconds: 5));
      await settle();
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
      await settle();
      await controller.notePlayed(60);
      await settle();
      await controller.notePlayed(48);
      await settle();
      await controller.notePlayed(62);
      await settle();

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
      await settle();
      for (final note in [60, 48, 62, 64, 67, 43]) {
        await controller.notePlayed(note);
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
      await settle();

      controller.runController.seek(const Duration(seconds: 1));
      await settle();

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
      await settle();

      controller.runController.togglePart('piano');
      await settle();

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
      await settle();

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
      await settle();

      controller.close();
      await settle();
      await controller.notePlayed(60);
      await settle();
      await controller.notePlayed(48);
      await settle();

      expect(store.state, isA<PlayAlongStoreInitialState>());
      expect(cursor.playing, isFalse);
    },
  );

  test(
    'given names in the app language '
    'when note names are turned on '
    'then the sheet writes the letters, then do re mi',
    () async {
      await controller.init(
        letterNames: const ['C', 'D', 'E', 'F', 'G', 'A', 'B'],
        solfegeNames: const ['Dó', 'Ré', 'Mi', 'Fá', 'Sol', 'Lá', 'Si'],
      );
      await settle();
      await controller.load('/songs/sheet.json');
      await settle();
      expect(sheet.options.noteNames, isNull);

      controller.viewController.setNoteNames(true);
      await settle();
      expect(sheet.options.noteNames?.first, 'C');

      controller.viewController.setNaming(NoteNamingEnum.solfege);
      await settle();
      expect(sheet.options.noteNames?.first, 'Dó');
    },
  );

  test(
    'given note names on '
    'when another song loads '
    'then its sheet writes them too',
    () async {
      controller.viewController.setNoteNames(true);
      await settle();

      await controller.load('/songs/sheet.json');
      await settle();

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
      await settle();
      expect(sheet.options.staffSpace, 10);

      controller.viewController.zoomIn();
      await settle();
      expect(sheet.options.staffSpace, 12.5);

      for (var i = 0; i < 20; i++) {
        controller.viewController.zoomOut();
      }
      expect(sheet.options.staffSpace, 6);
      expect(view.state.canZoomOut, isFalse);

      controller.viewController.resetZoom();
      await settle();
      expect(sheet.options.staffSpace, 10);
    },
  );

  test(
    'given a song open on lines down the page '
    'when the sheet is set to one line and back '
    'then it is laid out sideways, then down the page, at the same zoom',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.viewController.zoomIn();
      await settle();
      expect(sheet.options.horizontal, isFalse);

      controller.viewController.setHorizontal(true);
      await settle();
      expect(sheet.options.horizontal, isTrue);
      expect(view.state.horizontal, isTrue);
      expect(sheet.options.staffSpace, 12.5);

      controller.viewController.setHorizontal(false);
      await settle();
      expect(sheet.options.horizontal, isFalse);
    },
  );

  test(
    'given a song open, following the cursor '
    'when following is turned off '
    'then the sheet stops following it',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      expect(sheet.options.follow, isTrue);

      controller.viewController.setFollow(false);
      await settle();

      expect(sheet.options.follow, isFalse);
      expect(view.state.follow, isFalse);
    },
  );

  test(
    'given a song with a two-staff piano and one-staff drums '
    'when only the right hand is shown, then the left, then both, then neither '
    'then the piano staff of the other hand goes, the drums stay, '
    'and one hand always shows',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();

      controller.viewController.showHands({PlayAlongHandsEnum.right});
      await settle();
      expect(sheet.options.hiddenStaves, {1});

      controller.viewController.showHands({PlayAlongHandsEnum.left});
      await settle();
      expect(sheet.options.hiddenStaves, {0});

      controller.viewController.showHands({
        PlayAlongHandsEnum.right,
        PlayAlongHandsEnum.left,
      });
      await settle();
      expect(sheet.options.hiddenStaves, isEmpty);

      controller.viewController.showHands({});
      await settle();
      expect(view.state.hiddenHands, isEmpty);
    },
  );

  test(
    'given a song with a piano and drums '
    'when the drums are hidden, then shown again '
    'then the sheet leaves them out, then has them back, and the song '
    'keeps the choice',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();

      controller.viewController.showPart('drums', isShown: false);
      await settle();
      expect(sheet.options.hiddenParts, {'drums'});
      expect(view.state.hiddenParts, {'drums'});

      controller.viewController.showPart('drums', isShown: true);
      await settle();
      expect(sheet.options.hiddenParts, isEmpty);
    },
  );

  test(
    'given the drums switched off in playback '
    'when hiding the instruments switched off is on, then off '
    'then the sheet leaves the drums out, then shows them',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();

      controller.viewController.setMutedParts({'drums'});
      await settle();
      expect(view.state.hideMuted, isTrue);
      expect(sheet.options.hiddenParts, {'drums'});

      controller.viewController.setHideMuted(false);
      await settle();
      expect(sheet.options.hiddenParts, isEmpty);
    },
  );

  Future<void> run(int milliseconds) async {
    for (var t = 0; t < milliseconds; t += 10) {
      controller.advance(const Duration(milliseconds: 10));
      await settle();
    }
  }

  int? note(SongEventEntity e) => switch (e.event) {
    NoteOnEvent(:final note) || NoteOffEvent(:final note) => note,
    _ => null,
  };

  Set<String> sounds(List<SongEventEntity> events) => {
    for (final SongEventEntity(event: e) in events)
      switch (e) {
        NoteOnEvent(:final note) => '+$note',
        NoteOffEvent(:final note) => '-$note',
        _ => '?',
      },
  };

  test(
    'given a song open '
    'when it is listened to '
    'then each note plays as the cursor reaches it and stops at its end',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.playbackController.listen();
      await settle();

      expect(ready().expectedNotes, isEmpty);
      expect(sounds(controller.advance(const Duration(milliseconds: 250))), {
        '+60',
        '+48',
        '+36',
      });
      await settle();
      expect(sounds(controller.advance(const Duration(milliseconds: 500))), {
        '-60',
        '-36',
        '+62',
      });
      await settle();
      expect(sounds(controller.advance(const Duration(milliseconds: 500))), {
        '-62',
        '+64',
        '+67',
      });
      await settle();
      expect(sounds(controller.advance(const Duration(seconds: 1))), {
        '-48',
        '+43',
      });
      await settle();
    },
  );

  test(
    'given a piano on two staves and drums '
    'when the song is listened to '
    'then each note it starts carries its hand: the top staff the right, '
    'the other the left, a one-staff part either',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.playbackController.listen();
      await settle();

      final hands = {
        for (final event in controller.advance(
          const Duration(milliseconds: 250),
        ))
          note(event): event.hand,
      };

      expect(hands, {
        60: NoteHandEnum.right,
        48: NoteHandEnum.left,
        36: NoteHandEnum.either,
      });
    },
  );

  test(
    'given notes sounding '
    'when listening stops '
    'then they are let go and the song waits from the cursor',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.playbackController.listen();
      await settle();
      await run(1250);
      await settle();

      expect(sounds(controller.playbackController.stopListening()), {
        '-48',
        '-64',
        '-67',
      });
      await settle();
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
      await settle();
      controller.playbackController.listen();
      await settle();
      await run(1250);
      await settle();

      controller.runController.seek(Duration.zero);
      await settle();

      final events = controller.advance(const Duration(milliseconds: 100));
      expect(sounds(events), {'-64', '-67', '+60', '-48', '+48', '+36'});
      expect(
        events.indexWhere((e) => e.event is NoteOffEvent && note(e) == 48),
        lessThan(
          events.indexWhere((e) => e.event is NoteOnEvent && note(e) == 48),
        ),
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
      await settle();
      controller.playbackController.listen();
      await settle();
      controller.advance(const Duration(milliseconds: 2500));
      await settle();

      expect(sounds(controller.advance(const Duration(seconds: 2))), {
        '-60',
        '-48',
        '-36',
        '-62',
        '-64',
        '-67',
        '-43',
      });
      await settle();
      expect(ready().listening, isFalse);
      expect(ready().expectedNotes, {60, 48});
    },
  );

  test(
    'given a song at half speed '
    'when time passes '
    'then the cursor goes half as fast, and the speed carries to the sheet',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.setSpeed(0.5);
      await settle();
      controller.playbackController.listen();
      await settle();

      await run(1000);
      await settle();

      expect(cursor.quarters, closeTo(1, 1e-6));
      expect(cursor.speed, 0.5);
      expect(controller.runController.bpm, 60);
    },
  );

  RecentSongEntity recentSong(String path) => RecentSongEntity(
    path: path,
    title: path,
    openedAt: DateTime(2026),
  );

  test(
    'given songs opened before '
    'when the play-along starts or a song opens '
    'then the recent songs are shown',
    () async {
      songs.recentSongs = [recentSong('/a.mxl'), recentSong('/b.mxl')];
      await settle();

      await controller.init();
      await settle();
      expect([for (final s in recent.songs) s.path], ['/a.mxl', '/b.mxl']);

      songs.recentSongs = [
        recentSong('/songs/sheet.json'),
        ...songs.recentSongs,
      ];
      await settle();
      await controller.load('/songs/sheet.json');
      await settle();
      expect(recent.songs.first.path, '/songs/sheet.json');
    },
  );

  test(
    'given a recent song '
    'when it is forgotten '
    'then it leaves the list',
    () async {
      songs.recentSongs = [recentSong('/a.mxl'), recentSong('/b.mxl')];
      await settle();
      await controller.init();
      await settle();

      await controller.forget('/a.mxl');
      await settle();

      expect([for (final s in recent.songs) s.path], ['/b.mxl']);
    },
  );

  test(
    'given a song waiting on both hands '
    'when either hand is chosen and the right hand plays '
    'then it goes on, and the choice stays for the next song',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();

      controller.runController.setHands(PlayAlongHandsEnum.either);
      await settle();
      await controller.notePlayed(60);
      await settle();

      expect(ready().expectedNotes, {62});

      await controller.load('/songs/sheet.json');
      await settle();
      expect(view.state.hands, PlayAlongHandsEnum.either);
    },
  );

  test(
    'given a loop of the last note alone '
    'when it is played '
    'then the cursor runs on to the end and waits on it again',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.seek(const Duration(seconds: 2));
      await settle();
      controller.runController.setLoopStart();
      await settle();
      controller.runController.setLoopEnd();
      await settle();

      expect(
        (ready().loopStart, ready().loopEnd, ready().until),
        (4.0, 4.0, 8.0),
      );
      expect(ready().expectedNotes, {43});

      await controller.notePlayed(43);
      await settle();
      await run(2500);
      await settle();

      expect(cursor.quarters, 4);
      expect(ready().expectedNotes, {43});
    },
  );

  test(
    'given a loop from the second note to the third '
    'when both are played '
    'then it goes back to the second without waiting on the fourth',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.seek(const Duration(milliseconds: 500));
      await settle();
      controller.runController.setLoopStart();
      await settle();
      controller.runController.seek(const Duration(seconds: 1));
      await settle();
      controller.runController.setLoopEnd();
      await settle();

      expect(
        (ready().loopStart, ready().loopEnd, ready().until),
        (1.0, 2.0, 4.0),
      );

      await controller.notePlayed(62);
      await settle();

      await controller.notePlayed(64);
      await settle();

      await controller.notePlayed(67);
      await settle();
      await run(2000);
      await settle();

      expect(ready().expectedNotes, {62});
      expect(cursor.quarters, 1);
    },
  );

  test(
    'given a loop start '
    'when its end is set on an earlier note '
    'then the two swap',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.seek(const Duration(seconds: 1));
      await settle();
      controller.runController.setLoopStart();
      await settle();
      controller.runController.seek(Duration.zero);
      await settle();
      controller.runController.setLoopEnd();
      await settle();

      expect((ready().loopStart, ready().loopEnd), (0.0, 2.0));

      controller.runController.clearLoop();
      await settle();
      expect((ready().loopStart, ready().loopEnd), (null, null));
    },
  );

  test(
    'given a loop from the second note to the third '
    'when the sheet is tapped before it and played through '
    'then the cursor goes there, and back to the loop at its end',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.seek(const Duration(milliseconds: 500));
      await settle();
      controller.runController.setLoopStart();
      await settle();
      controller.runController.seek(const Duration(seconds: 1));
      await settle();
      controller.runController.setLoopEnd();
      await settle();
      controller.runController.seek(Duration.zero);
      await settle();

      expect(cursor.quarters, 0);
      expect(ready().expectedNotes, {60, 48});

      for (final note in [60, 48, 62, 64, 67]) {
        await controller.notePlayed(note);
      }
      await run(2000);

      expect(cursor.quarters, 1);
      expect(ready().expectedNotes, {62});
    },
  );

  test(
    'given a loop from the second note to the third '
    'when the sheet is tapped after it and played through '
    'then the song plays to its end, then back to the loop',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.seek(const Duration(milliseconds: 500));
      await settle();
      controller.runController.setLoopStart();
      await settle();
      controller.runController.seek(const Duration(seconds: 1));
      await settle();
      controller.runController.setLoopEnd();
      await settle();
      controller.runController.seek(const Duration(seconds: 2));
      await settle();

      expect(cursor.quarters, 4);
      expect(ready().expectedNotes, {43});

      await controller.notePlayed(43);
      await settle();
      await run(2500);
      await settle();

      expect(cursor.quarters, 1);
      expect(ready().expectedNotes, {62});
    },
  );

  test(
    'given a loop up to the chord on beat 3 '
    'when it is listened to past the next note '
    'then it lets go and plays it again',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.seek(const Duration(seconds: 1));
      await settle();
      controller.runController.setLoopEnd();
      await settle();
      controller.playbackController.listen();
      await settle();

      await run(1990);
      await settle();
      final events = controller.advance(const Duration(milliseconds: 20));

      expect(sounds(events), containsAll(['-64', '-67']));
      expect(ready().listening, isTrue);
      expect(cursor.quarters, 0);
      expect(sounds(controller.advance(const Duration(milliseconds: 10))), {
        '+60',
        '+48',
        '+36',
      });
      await settle();
    },
  );

  test(
    'given a flute you do not play and accompaniment on '
    'when the piano plays its first notes '
    'then the song plays the flute and the drums, never your notes',
    () async {
      final song = songFixture();
      songs.song = Result.success(
        SongEntity(
          title: song.title,
          timing: song.timing,
          score: ScoreEntity(
            sharps: 0,
            beatsPerBar: 4,
            bars: 2,
            groups: song.score.groups,
            staves: [
              ...song.score.staves,
              const ScoreStaffEntity(
                part: 'flute',
                name: 'Flute',
                abbreviation: 'Fl.',
                clef: ClefEnum.treble,
                measures: [
                  [
                    ScoreElementEntity(
                      start: 0,
                      offset: 0,
                      duration: 1,
                      type: 'quarter',
                      dots: 0,
                      rest: false,
                      notes: [
                        ScoreNoteEntity(
                          step: 0,
                          octave: 5,
                          alter: 0,
                          accidental: '',
                          tie: TieEnum.none,
                        ),
                      ],
                    ),
                  ],
                  [],
                ],
              ),
            ],
          ),
        ),
      );
      await settle();
      await controller.load('/songs/sheet.json');
      await settle();
      controller.viewController.setAccompaniment(true);
      await settle();
      expect(ready().parts, {'piano'});
      controller.advance(const Duration(milliseconds: 10));
      await settle();

      await controller.notePlayed(60);
      await settle();

      await controller.notePlayed(48);
      await settle();

      expect(sounds(controller.advance(const Duration(milliseconds: 100))), {
        '+72',
        '+36',
      });
      await settle();
    },
  );

  test(
    'given the right hand practised with the other hand on '
    'when the right hand plays '
    'then the song plays the left hand, and lets go when turned off',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.setHands(PlayAlongHandsEnum.right);
      await settle();
      controller.viewController.setAccompaniment(true);
      await settle();

      expect(controller.advance(const Duration(milliseconds: 10)), isEmpty);
      await settle();

      await controller.notePlayed(60);
      await settle();

      expect(sounds(controller.advance(const Duration(milliseconds: 100))), {
        '+48',
        '+36',
      });
      await settle();

      controller.viewController.setAccompaniment(false);
      await settle();
      expect(sounds(controller.advance(const Duration(milliseconds: 10))), {
        '-48',
        '-36',
      });
      await settle();
    },
  );

  test(
    'given a loop from the second note to the third '
    'when it is exported '
    'then your parts from its first note to the one after its last go out',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.seek(const Duration(milliseconds: 500));
      await settle();
      controller.runController.setLoopStart();
      await settle();
      controller.runController.seek(const Duration(seconds: 1));
      await settle();
      controller.runController.setLoopEnd();
      await settle();

      await controller.exportLoop(SelectionExportEnum.text);
      await settle();

      final (selection, export) = exports.copied.single;
      expect((selection.from, selection.until), (1.0, 4.0));
      expect(selection.parts, {'piano'});
      expect(export, SelectionExportEnum.text);
    },
  );

  test(
    'given restarting on mistakes, no loop, waiting on the chord on beat 3 '
    'when a wrong note is struck and let go '
    'then nothing moves while it is held, then it goes back to the bar',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.setRestartOnMistakes(true);
      await settle();
      await controller.notePlayed(60);
      await settle();
      await controller.notePlayed(48);
      await settle();
      await controller.notePlayed(62);
      await settle();

      await run(2000);
      await settle();
      expect(ready().expectedNotes, {64, 67});

      await controller.notePlayed(65);
      await settle();
      expect(ready().wrongNotes, {65});
      expect(ready().expectedNotes, {64, 67});

      controller.noteReleased(65);
      await settle();

      expect(ready().wrongNotes, isEmpty);
      expect(cursor.quarters, 0);
      expect(ready().expectedNotes, {60, 48});
    },
  );

  test(
    'given restarting on mistakes and a loop from the second note '
    'when two wrong notes are struck '
    'then it goes back to the loop when the last of them is let go',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.setRestartOnMistakes(true);
      await settle();
      controller.runController.seek(const Duration(milliseconds: 500));
      await settle();
      controller.runController.setLoopStart();
      await settle();
      await controller.notePlayed(62);
      await settle();
      await controller.notePlayed(65);
      await settle();
      await controller.notePlayed(66);
      await settle();
      controller.noteReleased(65);
      await settle();

      expect(ready().wrongNotes, {66});
      expect(ready().expectedNotes, {64, 67});

      controller.noteReleased(66);
      await settle();

      expect(cursor.quarters, 1);
      expect(ready().expectedNotes, {62});
    },
  );

  test(
    'given restarting on mistakes off '
    'when a wrong note is struck '
    'then it is let go as before',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();

      await controller.notePlayed(65);
      await settle();

      expect(ready().wrongNotes, isEmpty);
      expect(ready().expectedNotes, {60, 48});
    },
  );

  test(
    'given restarting on mistakes with either hand '
    'when the left hand lands just after the right hand moved the song on '
    'then it is no mistake',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.setRestartOnMistakes(true);
      await settle();
      controller.runController.setHands(PlayAlongHandsEnum.either);
      await settle();
      await controller.notePlayed(60);
      await settle();

      expect(ready().expectedNotes, {62});

      await controller.notePlayed(48);
      await settle();

      controller.noteReleased(48);
      await settle();

      expect(ready().wrongNotes, isEmpty);
      expect(ready().expectedNotes, {62});
    },
  );

  test(
    'given restarting on mistakes '
    'when the chord just played is struck again '
    'then it is no mistake, but a note from neither step is',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.setRestartOnMistakes(true);
      await settle();
      await controller.notePlayed(60);
      await settle();
      await controller.notePlayed(48);
      await settle();
      await controller.notePlayed(60);
      await settle();
      await controller.notePlayed(65);
      await settle();

      expect(ready().wrongNotes, {65});
    },
  );

  test(
    'given fingering pasted for the first chord '
    'when the song waits on it '
    'then its fingers are shown on its keys',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      final song = ready().song;
      fingerings
        ..pasted = SongEntity(
          title: song.title,
          timing: song.timing,
          score: FingeringScoreModel(song.score, {
            FingeringScoreModel.key(
              0,
              0,
              song.score.staves[0].measures[0][0].notes.single,
            ): '1',
            FingeringScoreModel.key(
              1,
              0,
              song.score.staves[1].measures[0][0].notes.single,
            ): '5',
          }).toScore(),
        )
        ..notes = 2;

      final pasted = await controller.fingeringController.pasteFingering();
      await settle();

      expect(pasted!.notes, 2);
      expect(ready().hasFingering, isTrue);
      expect(ready().expectedFingers, {60: '1', 48: '5'});
      expect(
        sheet.score!.staves[0].measures[0][0].notes.single.fingering,
        '1',
      );
    },
  );

  test(
    'given a loop and the left hand practised '
    'when fingering is asked for '
    'then the request covers the loop, your parts and the left hand only',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.seek(const Duration(milliseconds: 500));
      await settle();
      controller.runController.setLoopStart();
      await settle();
      controller.runController.setHands(PlayAlongHandsEnum.left);
      await settle();

      await controller.fingeringController.askFingering(
        FingeringRequestModeEnum.safe,
      );
      await settle();

      final (selection, right, left, mode) = fingerings.requests.single;
      expect(selection.from, 1);
      expect(selection.parts, {'piano'});
      expect((right, left), (false, true));
      expect(mode, FingeringRequestModeEnum.safe);
    },
  );

  test(
    'given a song left on beat 3, looped from beat 2, only the piano, on one line '
    'when it is opened again '
    'then it waits on that chord, with that loop',
    () async {
      places.places['/songs/sheet.json'] = const SongPlaceEntity(
        quarters: 2,
        loopStart: 1,
        loopEnd: 2,
        parts: {'piano'},
        hands: PlayAlongHandsEnum.right,
        speed: 0.5,
        noteNames: true,
        zoom: 1.5,
        horizontal: true,
        leftHandHidden: true,
      );
      await settle();

      await controller.load('/songs/sheet.json');
      await settle();

      expect(ready().expectedNotes, {64, 67});
      expect((ready().loopStart, ready().loopEnd), (1.0, 2.0));
      expect(ready().parts, {'piano'});
      expect(
        (view.state.hands, view.state.speed),
        (PlayAlongHandsEnum.right, 0.5),
      );
      expect(cursor.speed, 0.5);
      expect(
        (view.state.noteNames, view.state.zoom),
        (true, 1.5),
      );
      expect(sheet.options.noteNames, view.state.letterNames);
      expect(sheet.options.staffSpace, view.state.staffSpace);
      expect(sheet.options.horizontal, isTrue);
      expect(sheet.options.hiddenStaves, {1});
    },
  );

  test(
    'given a song open '
    'when it is set to one line and its right hand hidden '
    'then both are kept with its place',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();

      controller.viewController.setHorizontal(true);

      await settle();

      controller.viewController.showHands({PlayAlongHandsEnum.left});
      await settle();

      await controller.keepPlace();
      await settle();

      final kept = places.places['/songs/sheet.json']!;
      expect(
        (kept.horizontal, kept.rightHandHidden, kept.leftHandHidden),
        (true, true, false),
      );
    },
  );

  test(
    'given a song being practised '
    'when frames pass in one bar, then the loop is set, then another song opens '
    'then it is kept once, again for the loop, and exactly before leaving',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.advance(const Duration(milliseconds: 16));
      await settle();
      final first = places.saves;
      controller.advance(const Duration(milliseconds: 16));
      await settle();
      await controller.notePlayed(60);
      await settle();
      await controller.notePlayed(48);
      await settle();
      controller.advance(const Duration(milliseconds: 16));
      await settle();
      expect(places.saves, first);

      controller.runController.setLoopStart();
      await settle();
      controller.advance(const Duration(milliseconds: 16));
      await settle();

      expect(places.saves, first + 1);

      await controller.notePlayed(62);
      await settle();

      controller.advance(const Duration(milliseconds: 16));
      await settle();
      expect(places.saves, first + 1);
      controller.runController.setSpeed(0.75);
      await settle();
      controller.advance(const Duration(milliseconds: 16));
      await settle();

      expect(places.saves, first + 2);
      expect(places.places['/songs/sheet.json']!.speed, 0.75);
      controller.viewController.zoomIn();
      await settle();
      controller.advance(const Duration(milliseconds: 16));
      await settle();

      expect(places.saves, first + 3);
      expect(places.places['/songs/sheet.json']!.zoom, 1.25);
      await controller.load('/songs/sheet.json');
      await settle();

      expect(places.saves, greaterThanOrEqualTo(first + 4));
      expect(ready().expectedNotes, {64, 67});
    },
  );

  test(
    'given recent songs '
    'when the play-along starts '
    'then the latest one opens',
    () async {
      songs.recentSongs = [
        RecentSongEntity(
          path: '/songs/sheet.json',
          title: 'Fixture',
          openedAt: DateTime(2026),
        ),
      ];
      await settle();

      await controller.init();
      await settle();

      expect(songs.loaded, ['/songs/sheet.json']);
      expect(store.state, isA<PlayAlongStoreSuccessState>());
    },
  );

  test(
    'given the latest song closed before the app quit '
    'when the play-along starts '
    'then it starts with no song',
    () async {
      songs.recentSongs = [
        RecentSongEntity(
          path: '/songs/sheet.json',
          title: 'Fixture',
          openedAt: DateTime(2026),
        ),
      ];
      await settle();
      await controller.init();
      await settle();

      controller.close();
      await settle();
      await pumpEventQueue();
      songs.loaded.clear();
      await settle();
      await controller.init();
      await settle();

      expect(songs.open, isFalse);
      expect(songs.loaded, isEmpty);
      expect(store.state, isA<PlayAlongStoreInitialState>());
    },
  );

  test(
    'given a song practised live '
    'when its first notes are played, then time runs past the next '
    'then the cursor waits for the first, runs in tempo, and the next is missed',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.setPracticeMode(PracticeModeEnum.live);
      await settle();
      expect(cursor.moving, isFalse);

      await controller.notePlayed(60);
      await settle();

      await controller.notePlayed(48);
      await settle();
      expect(cursor.moving, isTrue);
      expect(ready().live.playedNotes, 2);

      controller.advance(const Duration(milliseconds: 750));
      await settle();
      expect(ready().live.missed, isEmpty);
      controller.advance(const Duration(milliseconds: 300));
      await settle();
      expect(ready().live.missed, {const NoteStartRecord(start: 1, note: 62)});
      expect(ready().step?.quarters, 2);

      await controller.notePlayed(61);
      await settle();
      expect(ready().live.wrong, 1);
      expect(ready().wrongNotes, {61});
    },
  );

  test(
    'given a song practised live, waiting on its first note '
    'when other notes are struck '
    'then none is wrong: nothing counts before it starts',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.setPracticeMode(PracticeModeEnum.live);
      await settle();
      await controller.notePlayed(61);
      await settle();
      await controller.notePlayed(65);
      await settle();

      expect(ready().wrongNotes, isEmpty);
      expect(ready().live.wrong, 0);
      expect(cursor.moving, isFalse);
    },
  );

  group('given a song practised live with what is played drawn', () {
    List<ScoreTraceEntity> drawn() => traces.sheet.traces;
    HeardPitchEntity pitchAt(double midi) => HeardPitchEntity(
      frequency: 440 * math.pow(2, (midi - 69) / 12).toDouble(),
    );

    setUp(() async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.setPracticeMode(PracticeModeEnum.live);
      await settle();
    });

    test('when the microphone hears a pitch a little sharp '
        'then a dot is drawn where the cursor is, at its cents', () {
      controller.traceController.heard([pitchAt(60.3)]);

      expect(drawn().single.note, 60);
      expect(drawn().single.dots, isTrue);
      expect(drawn().single.points.single.quarters, 0);
      expect(drawn().single.points.single.cents, closeTo(30, 1e-6));
    });

    test('when it hears two pitches at once, then one as the cursor moves '
        'then each is a dot, by the note nearest it', () async {
      controller.traceController.heard([pitchAt(62.1), pitchAt(69)]);
      await controller.notePlayed(60);
      await settle();
      controller.advance(const Duration(milliseconds: 250));
      await settle();

      controller.traceController.heard([pitchAt(61.8)]);

      final byNote = {for (final t in drawn()) t.note: t.points};
      expect(byNote.keys, unorderedEquals([62, 69]));
      expect(byNote[62]!.map((p) => p.quarters), [0, 0.5]);
      expect(byNote[62]!.last.cents, closeTo(-20, 1e-6));
      expect(byNote[69], hasLength(1));
    });

    test(
      'when notes are struck '
      'then the strike alone draws nothing: only pitches sounding do',
      () async {
        await controller.notePlayed(60);
        controller.noteReleased(60);
        await settle();

        expect(drawn(), isEmpty);
      },
    );

    test('when pitches sounding come from any input '
        'then they are drawn as those heard are', () {
      controller.traceController.sounding([pitchAt(64)]);

      expect(drawn().single.note, 64);
      expect(drawn().single.points.single.cents, 0);
    });

    test('when the microphone hears a note an octave and more away louder '
        'than one a semitone from the note expected '
        'then the one near the note expected is the primary', () {
      final expected =
          (store.state as PlayAlongStoreSuccessState).step!.notes.first;

      final primary = controller.traceController.primary([
        pitchAt(expected + 21.0),
        pitchAt(expected + 1.0),
      ]);

      expect(primary.note, expected + 1);
    });

    test('when practice starts over then the dots are cleared', () {
      controller.traceController.heard([pitchAt(60)]);
      controller.runController.startOver();

      expect(drawn(), isEmpty);
    });

    test(
      'when drawing is turned off then pitches heard draw nothing',
      () async {
        controller.traceController.setTrace(false);
        await settle();
        controller.traceController.heard([pitchAt(60)]);

        expect(drawn(), isEmpty);
      },
    );
  });

  test(
    'given a song practised, its first chord played with the microphone on '
    'when what was played is exported '
    "then it holds the notes, the readings and the song's notes over that time",
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      await controller.notePlayed(60);
      await settle();
      controller.traceController.heard(const [
        HeardPitchEntity(
          frequency: 261.6,
        ),
      ]);
      await settle();
      controller.advance(const Duration(milliseconds: 250));
      await settle();
      controller.noteReleased(60);
      await settle();

      await controller.sessionController.exportSession();
      await settle();

      final session = sessions.exported.single;
      expect(session.title, songFixture().title);
      expect(session.notes.single.note, 60);
      expect(session.heard.single.pitches.single.note, 60);
      expect(session.expected.map((n) => n.note), contains(60));
      expect(controller.session.exported, '/home/exports/session.txt');
    },
  );

  test(
    'given something played over a song '
    'when the song closes '
    'then what was played is forgotten',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      await controller.notePlayed(60);
      await settle();
      controller.noteReleased(60);
      await settle();
      controller.close();
      await settle();

      expect(controller.session.played, isEmpty);
      expect(controller.session.struck, isEmpty);
    },
  );

  test(
    'given a song practised '
    'when paused and its first chord is played, then time passes '
    'then nothing is taken: the cursor holds and nothing is logged',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();

      controller.playbackController.togglePause();
      await settle();
      await controller.notePlayed(60);
      await settle();
      await controller.notePlayed(48);
      await settle();
      controller.advance(const Duration(milliseconds: 250));
      await settle();

      expect(controller.session.paused, isTrue);
      expect(ready().expectedNotes, {60, 48});
      expect(cursor.quarters, 0);
      expect(controller.session.started, isFalse);
    },
  );

  test(
    'given a paused song '
    'when it goes on and the first chord is played '
    'then the song moves on',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.playbackController.togglePause();
      await settle();
      controller.playbackController.togglePause();
      await settle();
      await controller.notePlayed(60);
      await settle();
      await controller.notePlayed(48);
      await settle();

      expect(controller.session.paused, isFalse);
      expect(ready().expectedNotes, {62});
    },
  );

  test(
    'given a song being listened to '
    'when paused '
    'then the playback stops',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.playbackController.listen();
      await settle();
      controller.playbackController.togglePause();
      await settle();

      expect(ready().listening, isFalse);
    },
  );

  test(
    'given notes played and drawn over a song '
    'when what was played is cleared '
    'then the log and the dots are gone',
    () async {
      await controller.load('/songs/sheet.json');
      await settle();
      await controller.notePlayed(60);
      await settle();
      controller.traceController.heard(const [
        HeardPitchEntity(
          frequency: 261.6,
        ),
      ]);
      await settle();
      controller.sessionController.clear();
      await settle();

      expect(controller.session.started, isFalse);
      expect(controller.session.heard, isEmpty);
      expect(traces.sheet.traces, isEmpty);
    },
  );

  group('given a song scored live', () {
    ScoreAttemptEntity result() => ready().result!;

    Future<void> run(Duration by) async {
      for (var t = Duration.zero; t < by; t += _frame) {
        controller.advance(_frame);
        await settle();
      }
    }

    Future<void> playWhole() async {
      await controller.notePlayed(60);
      await settle();
      await controller.notePlayed(48);
      await settle();
      await run(const Duration(milliseconds: 500));
      await settle();
      controller.noteReleased(60);
      await settle();
      await controller.notePlayed(62);
      await settle();
      await run(const Duration(milliseconds: 500));
      await settle();
      controller.noteReleased(62);
      await settle();
      await controller.notePlayed(64);
      await settle();
      await controller.notePlayed(67);
      await settle();
      await run(const Duration(seconds: 1));
      await settle();
      controller.noteReleased(48);
      await settle();
      await controller.notePlayed(43);
      await settle();
      await run(const Duration(seconds: 1));
      await settle();
      controller.noteReleased(64);
      await settle();
      controller.noteReleased(67);
      await settle();
      controller.noteReleased(43);
      await settle();
      await run(const Duration(seconds: 2));
      await settle();
    }

    test('when every note is played in time to the end '
        'then it ends with 100, over the whole song', () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.setPracticeMode(PracticeModeEnum.live);
      await settle();

      await playWhole();
      await settle();

      expect(result().score, 100);
      expect(result().playedNotes, 6);
      expect(result().missed, 0);
      expect(result().whole, isTrue);
      expect((result().firstBar, result().lastBar), (1, 2));
      expect(ready().canSaveResult, isTrue);
    });

    test('when its first notes are played in time '
        'then the score is their share of the whole song', () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.setPracticeMode(PracticeModeEnum.live);
      await settle();

      await controller.notePlayed(60);
      await settle();
      expect(ready().live.score, 8);

      await controller.notePlayed(48);
      await settle();
      expect(ready().live.score, 17);
    });

    test('when a note is held, or let go early '
        'then the score grows or stays, and never drops', () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.setPracticeMode(PracticeModeEnum.live);
      await settle();
      await controller.notePlayed(60);
      await settle();
      await controller.notePlayed(48);
      await settle();

      await run(const Duration(milliseconds: 100));
      await settle();
      final scoreBefore = ready().live.score;
      controller.noteReleased(48);
      await settle();
      expect(ready().live.score, scoreBefore);

      await run(const Duration(milliseconds: 400));
      await settle();
      controller.noteReleased(60);
      await settle();
      expect(ready().live.score, greaterThan(scoreBefore));
      expect(ready().live.letGoEarly, 1);
      expect(ready().live.letGoInTime, 1);
    });

    test('when a note is struck late, while it lasts '
        'then it is no mistake, and is worth less', () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.setPracticeMode(PracticeModeEnum.live);
      await settle();
      await controller.notePlayed(60);
      await settle();
      await controller.notePlayed(48);
      await settle();

      await run(const Duration(milliseconds: 750));
      await settle();
      await controller.notePlayed(62);
      await settle();

      expect(ready().live.wrong, 0);
      expect(ready().wrongNotes, isEmpty);
      expect(ready().live.missed, isEmpty);
      expect(ready().live.score, 20);
    });

    test('when keys are tried before the first note, then it stops there '
        'then those are not mistakes, and all the rest is missed', () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.setPracticeMode(PracticeModeEnum.live);
      await settle();
      await controller.notePlayed(61);
      await settle();
      await controller.notePlayed(60);
      await settle();
      await controller.notePlayed(48);
      await settle();

      await run(const Duration(seconds: 6));
      await settle();

      expect(result().wrong, 0);
      expect(result().playedNotes, 2);
      expect(result().missed, 4);
      expect(result().letGoLate, 2);
      expect(result().score, 25);
    });

    test('when the next run starts '
        'then the last result goes', () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.setPracticeMode(PracticeModeEnum.live);
      await settle();
      await playWhole();
      await settle();

      controller.runController.startOver();
      await settle();

      expect(ready().result, isNull);
      expect(ready().live.judged, 0);
    });

    test('when a loop comes round '
        'then its result stays until the next first note, and is not the '
        'whole song', () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.setPracticeMode(PracticeModeEnum.live);
      await settle();
      controller.runController.seek(const Duration(milliseconds: 500));
      await settle();
      controller.runController.setLoopStart();
      await settle();
      controller.runController.setLoopEnd();
      await settle();
      await controller.notePlayed(62);
      await settle();

      await run(const Duration(milliseconds: 600));
      await settle();

      expect(result().score, 100);
      expect(result().whole, isFalse);
      expect((result().firstBar, result().lastBar), (1, 1));

      await controller.notePlayed(62);
      await settle();
      expect(ready().result, isNull);
    });

    test('when a level opens after practising slowly with one hand '
        'then it is live, at full speed and with both hands, and no place '
        'is kept', () async {
      await controller.load('/songs/sheet.json');
      await settle();
      controller.runController.setSpeed(0.5);
      await settle();
      controller.runController.setHands(PlayAlongHandsEnum.left);
      await settle();

      await controller.openLevel(FakeLevelRepository.level);
      await settle();

      expect(view.state.mode, PracticeModeEnum.wait);
      expect(view.state.speed, 1);
      expect(view.state.hands, PlayAlongHandsEnum.both);
      await playWhole();
      await settle();
      await controller.keepPlace();
      await settle();
      expect(result().score, 100);
      expect(ready().canSaveResult, isTrue);
      expect(places.places.keys, ['/songs/sheet.json']);
    });

    test('when a level is started from its middle '
        'then its score can not be saved', () async {
      await controller.openLevel(FakeLevelRepository.level);
      await settle();
      controller.runController.seek(const Duration(milliseconds: 500));
      await settle();
      await controller.notePlayed(62);
      await settle();

      await run(const Duration(seconds: 5));
      await settle();

      expect(result().whole, isFalse);
      expect(ready().canSaveResult, isFalse);
    });

    group('of six bars', () {
      setUp(() => songs.song = Result.success(longSongFixture()));

      // A bar lasts 2 s, and so does each note.
      Future<void> playHolding(Duration held, {bool pedal = false}) async {
        await controller.load('/songs/sheet.json');
        await settle();
        controller.runController.setPracticeMode(PracticeModeEnum.live);
        await settle();
        await controller.scoringController.pedal(isPressed: pedal);
        await settle();

        for (var bar = 0; bar < 6; bar++) {
          await controller.notePlayed(60);
          await run(held);
          controller.noteReleased(60);
          await settle();
          while (bar < 5 && cursor.quarters < (bar + 1) * 4 - 1e-6) {
            controller.advance(_frame);
            await settle();
          }
        }
        await run(const Duration(seconds: 3));
      }

      test('when every note is held, let go within the margin of its end '
          'then nothing is taken off', () async {
        await playHolding(const Duration(milliseconds: 1920));

        expect(result().playedNotes, 6);
        expect(result().letGoEarly, 0);
        expect(result().score, 100);
      });

      test(
        'when every note is let go at once '
        'then only what pressing is worth is left',
        () async {
          await playHolding(const Duration(milliseconds: 48));

          expect(result().playedNotes, 6);
          expect(result().letGoEarly, 6);
          expect(result().score, inInclusiveRange(50, 52));
        },
      );

      test('when the keys are let go but the pedal holds them '
          'then they count as held', () async {
        await playHolding(const Duration(milliseconds: 48), pedal: true);

        expect(result().letGoEarly, 0);
        expect(result().score, 100);
      });

      test('when moved by a bar, forward and back '
          'then the cursor is at the bar after, then at the start', () async {
        await controller.load('/songs/sheet.json');
        await settle();

        controller.runController.moveByBar(isForward: true);
        await settle();
        expect(cursor.quarters, 4);
        controller.runController.moveByBar(isForward: true);
        await settle();
        expect(cursor.quarters, 8);
        controller.runController.moveByBar(isForward: false);
        await settle();
        controller.runController.moveByBar(isForward: false);
        await settle();
        controller.runController.moveByBar(isForward: false);
        await settle();

        expect(cursor.quarters, 0);
      });
    });
  });
}
