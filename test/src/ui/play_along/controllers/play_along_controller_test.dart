import 'dart:math' as math;

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/heard_pitch_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/practice_mode_enum.dart';
import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/domain/dto/entities/note_naming_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/song_place_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/fingering_request_mode_enum.dart';
import 'package:vaibe_piano/src/external/dto/models/fingering/fingering_score_model.dart';
import 'package:vaibe_piano/src/domain/dto/entities/song_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along_hands_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/recent_song_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/selection_export_enum.dart';
import 'package:vaibe_piano/src/domain/failures/song_failure.dart';
import 'package:vaibe_piano/src/external/repositories/play_along_repository_impl.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_controller.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_cursor_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_trace_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_recent_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_view_store.dart';

import '../../../fakes/fake_repositories.dart';
import '../../../fixtures/song_fixture.dart';

import 'package:vaibe_piano/src/domain/dto/entities/song_event_entity.dart';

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

  setUp(() {
    songs = FakeSongRepository()..song = Result.success(songFixture());
    store = PlayAlongStore();
    cursor = PlayAlongCursorStore();
    view = PlayAlongViewStore();
    recent = PlayAlongRecentStore();
    sheet = ScoreViewStore();
    controller = PlayAlongController(
      songs,
      PlayAlongRepositoryImpl(),
      exports = FakeSelectionExportRepository(),
      fingerings = FakeFingeringRepository(),
      places = FakeSongPlaceRepository(),
      store: store,
      cursor: cursor,
      viewStore: view,
      recentStore: recent,
      traces: traces = PlayAlongTraceStore(),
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

      controller.close();
      controller
        ..notePlayed(60)
        ..notePlayed(48);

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
      await controller.load('/songs/sheet.json');
      expect(sheet.options.noteNames, isNull);

      controller.setNoteNames(true);
      expect(sheet.options.noteNames?.first, 'C');

      controller.setNaming(NoteNamingEnum.solfege);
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

  test(
    'given a song open on lines down the page '
    'when the sheet is set to one line and back '
    'then it is laid out sideways, then down the page, at the same zoom',
    () async {
      await controller.load('/songs/sheet.json');
      controller.zoomIn();
      expect(sheet.options.horizontal, isFalse);

      controller.setHorizontal(true);
      expect(sheet.options.horizontal, isTrue);
      expect(view.state.horizontal, isTrue);
      expect(sheet.options.staffSpace, 12.5);

      controller.setHorizontal(false);
      expect(sheet.options.horizontal, isFalse);
    },
  );

  test(
    'given a song open, following the cursor '
    'when following is turned off '
    'then the sheet stops following it',
    () async {
      await controller.load('/songs/sheet.json');
      expect(sheet.options.follow, isTrue);

      controller.setFollow(false);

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

      controller.showHands({PlayAlongHandsEnum.right});
      expect(sheet.options.hiddenStaves, {1});

      controller.showHands({PlayAlongHandsEnum.left});
      expect(sheet.options.hiddenStaves, {0});

      controller.showHands({PlayAlongHandsEnum.right, PlayAlongHandsEnum.left});
      expect(sheet.options.hiddenStaves, isEmpty);

      controller.showHands({});
      expect(view.state.hiddenHands, isEmpty);
    },
  );

  // Like the app: a frame at a time.
  void run(int milliseconds) {
    for (var t = 0; t < milliseconds; t += 10) {
      controller.advance(const Duration(milliseconds: 10));
    }
  }

  int? note(SongEventEntity e) => switch (e.event) {
    NoteOn(:final note) || NoteOff(:final note) => note,
    _ => null,
  };

  Set<String> sounds(List<SongEventEntity> events) => {
    for (final SongEventEntity(event: e) in events)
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
        events.indexWhere((e) => e.event is NoteOff && note(e) == 48),
        lessThan(
          events.indexWhere((e) => e.event is NoteOn && note(e) == 48),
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

  test(
    'given a song at half speed '
    'when time passes '
    'then the cursor goes half as fast, and the speed carries to the sheet',
    () async {
      await controller.load('/songs/sheet.json');
      controller
        ..setSpeed(0.5)
        ..listen();

      run(1000);

      expect(cursor.quarters, closeTo(1, 1e-6));
      expect(cursor.speed, 0.5);
      expect(controller.bpm, 60);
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

      await controller.init();
      expect([for (final s in recent.songs) s.path], ['/a.mxl', '/b.mxl']);

      songs.recentSongs = [
        recentSong('/songs/sheet.json'),
        ...songs.recentSongs,
      ];
      await controller.load('/songs/sheet.json');
      expect(recent.songs.first.path, '/songs/sheet.json');
    },
  );

  test(
    'given a recent song '
    'when it is forgotten '
    'then it leaves the list',
    () async {
      songs.recentSongs = [recentSong('/a.mxl'), recentSong('/b.mxl')];
      await controller.init();

      await controller.forget('/a.mxl');

      expect([for (final s in recent.songs) s.path], ['/b.mxl']);
    },
  );

  test(
    'given a song waiting on both hands '
    'when either hand is chosen and the right hand plays '
    'then it goes on, and the choice stays for the next song',
    () async {
      await controller.load('/songs/sheet.json');

      controller
        ..setHands(PlayAlongHandsEnum.either)
        ..notePlayed(60);

      expect(ready().expectedNotes, {62});

      await controller.load('/songs/sheet.json');
      expect(view.state.hands, PlayAlongHandsEnum.either);
    },
  );

  test(
    'given a loop of the last note alone '
    'when it is played '
    'then the cursor runs on to the end and waits on it again',
    () async {
      await controller.load('/songs/sheet.json');
      controller
        ..seek(const Duration(seconds: 2))
        ..setLoopStart()
        ..setLoopEnd();
      expect(
        (ready().loopStart, ready().loopEnd, ready().until),
        (4.0, 4.0, 8.0),
      );
      expect(ready().expectedNotes, {43});

      controller.notePlayed(43);
      run(2500);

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
      controller
        ..seek(const Duration(milliseconds: 500))
        ..setLoopStart()
        ..seek(const Duration(seconds: 1))
        ..setLoopEnd();
      expect(
        (ready().loopStart, ready().loopEnd, ready().until),
        (1.0, 2.0, 4.0),
      );

      controller
        ..notePlayed(62)
        ..notePlayed(64)
        ..notePlayed(67);
      run(2000);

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
      controller
        ..seek(const Duration(seconds: 1))
        ..setLoopStart()
        ..seek(Duration.zero)
        ..setLoopEnd();
      expect((ready().loopStart, ready().loopEnd), (0.0, 2.0));

      controller.clearLoop();
      expect((ready().loopStart, ready().loopEnd), (null, null));
    },
  );

  test(
    'given a loop from the second note to the third '
    'when the sheet is tapped before it and played through '
    'then the cursor goes there, and back to the loop at its end',
    () async {
      await controller.load('/songs/sheet.json');
      controller
        ..seek(const Duration(milliseconds: 500))
        ..setLoopStart()
        ..seek(const Duration(seconds: 1))
        ..setLoopEnd()
        ..seek(Duration.zero);

      expect(cursor.quarters, 0);
      expect(ready().expectedNotes, {60, 48});

      for (final note in [60, 48, 62, 64, 67]) {
        controller.notePlayed(note);
      }
      run(2000);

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
      controller
        ..seek(const Duration(milliseconds: 500))
        ..setLoopStart()
        ..seek(const Duration(seconds: 1))
        ..setLoopEnd()
        ..seek(const Duration(seconds: 2));

      expect(cursor.quarters, 4);
      expect(ready().expectedNotes, {43});

      controller.notePlayed(43);
      run(2500);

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
      controller
        ..seek(const Duration(seconds: 1))
        ..setLoopEnd()
        ..listen();

      run(1990);
      final events = controller.advance(const Duration(milliseconds: 20));

      expect(sounds(events), containsAll(['-64', '-67']));
      expect(ready().listening, isTrue);
      expect(cursor.quarters, 0);
      expect(sounds(controller.advance(const Duration(milliseconds: 10))), {
        '+60',
        '+48',
      });
    },
  );

  test(
    'given a flute you do not play and accompaniment on '
    'when the piano plays its first notes '
    'then the song plays the flute, never your notes',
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
      await controller.load('/songs/sheet.json');
      controller.setAccompaniment(true);
      expect(ready().parts, {'piano'});
      controller.advance(const Duration(milliseconds: 10));

      controller
        ..notePlayed(60)
        ..notePlayed(48);

      expect(sounds(controller.advance(const Duration(milliseconds: 100))), {
        '+72',
      });
    },
  );

  test(
    'given the right hand practised with the other hand on '
    'when the right hand plays '
    'then the song plays the left hand, and lets go when turned off',
    () async {
      await controller.load('/songs/sheet.json');
      controller
        ..setHands(PlayAlongHandsEnum.right)
        ..setAccompaniment(true);
      expect(controller.advance(const Duration(milliseconds: 10)), isEmpty);

      controller.notePlayed(60);

      expect(sounds(controller.advance(const Duration(milliseconds: 100))), {
        '+48',
      });

      controller.setAccompaniment(false);
      expect(sounds(controller.advance(const Duration(milliseconds: 10))), {
        '-48',
      });
    },
  );

  test(
    'given a loop from the second note to the third '
    'when it is exported '
    'then your parts from its first note to the one after its last go out',
    () async {
      await controller.load('/songs/sheet.json');
      controller
        ..seek(const Duration(milliseconds: 500))
        ..setLoopStart()
        ..seek(const Duration(seconds: 1))
        ..setLoopEnd();

      await controller.exportLoop(SelectionExportEnum.text);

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
      controller
        ..setRestartOnMistakes(true)
        ..notePlayed(60)
        ..notePlayed(48)
        ..notePlayed(62);
      run(2000);
      expect(ready().expectedNotes, {64, 67});

      controller.notePlayed(65);
      expect(ready().wrongNotes, {65});
      expect(ready().expectedNotes, {64, 67});

      controller.noteReleased(65);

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
      controller
        ..setRestartOnMistakes(true)
        ..seek(const Duration(milliseconds: 500))
        ..setLoopStart()
        ..notePlayed(62)
        ..notePlayed(65)
        ..notePlayed(66)
        ..noteReleased(65);
      expect(ready().wrongNotes, {66});
      expect(ready().expectedNotes, {64, 67});

      controller.noteReleased(66);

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

      controller.notePlayed(65);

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
      controller
        ..setRestartOnMistakes(true)
        ..setHands(PlayAlongHandsEnum.either)
        ..notePlayed(60);
      expect(ready().expectedNotes, {62});

      controller
        ..notePlayed(48)
        ..noteReleased(48);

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
      controller
        ..setRestartOnMistakes(true)
        ..notePlayed(60)
        ..notePlayed(48)
        ..notePlayed(60)
        ..notePlayed(65);

      expect(ready().wrongNotes, {65});
    },
  );

  test(
    'given fingering pasted for the first chord '
    'when the song waits on it '
    'then its fingers are shown on its keys',
    () async {
      await controller.load('/songs/sheet.json');
      final song = ready().song;
      fingerings
        ..pasted = SongEntity(
          title: song.title,
          timing: song.timing,
          score: FingeringScoreModel.apply(song.score, {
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
          }),
        )
        ..notes = 2;

      final pasted = await controller.pasteFingering();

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
      controller
        ..seek(const Duration(milliseconds: 500))
        ..setLoopStart()
        ..setHands(PlayAlongHandsEnum.left);

      await controller.askFingering(FingeringRequestModeEnum.safe);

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
        naming: NoteNamingEnum.solfege,
        zoom: 1.5,
        horizontal: true,
        leftHandHidden: true,
      );

      await controller.load('/songs/sheet.json');

      expect(ready().expectedNotes, {64, 67});
      expect((ready().loopStart, ready().loopEnd), (1.0, 2.0));
      expect(ready().parts, {'piano'});
      expect(
        (view.state.hands, view.state.speed),
        (PlayAlongHandsEnum.right, 0.5),
      );
      expect(cursor.speed, 0.5);
      expect(
        (view.state.noteNames, view.state.naming, view.state.zoom),
        (
          true,
          NoteNamingEnum.solfege,
          1.5,
        ),
      );
      expect(sheet.options.noteNames, view.state.solfegeNames);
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

      controller
        ..setHorizontal(true)
        ..showHands({PlayAlongHandsEnum.left});
      await controller.keepPlace();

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
      controller.advance(const Duration(milliseconds: 16));
      final first = places.saves;
      controller
        ..advance(const Duration(milliseconds: 16))
        ..notePlayed(60)
        ..notePlayed(48)
        ..advance(const Duration(milliseconds: 16));
      expect(places.saves, first);

      controller
        ..setLoopStart()
        ..advance(const Duration(milliseconds: 16));
      expect(places.saves, first + 1);

      controller
        ..notePlayed(62)
        ..advance(const Duration(milliseconds: 16));
      expect(places.saves, first + 1);
      controller
        ..setSpeed(0.75)
        ..advance(const Duration(milliseconds: 16));
      expect(places.saves, first + 2);
      expect(places.places['/songs/sheet.json']!.speed, 0.75);
      controller
        ..zoomIn()
        ..advance(const Duration(milliseconds: 16));
      expect(places.saves, first + 3);
      expect(places.places['/songs/sheet.json']!.zoom, 1.25);
      await controller.load('/songs/sheet.json');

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

      await controller.init();

      expect(songs.loaded, ['/songs/sheet.json']);
      expect(store.state, isA<PlayAlongStoreReadyState>());
    },
  );

  test(
    'given a song practised live '
    'when its first notes are played, then time runs past the next '
    'then the cursor waits for the first, runs in tempo, and the next is missed',
    () async {
      await controller.load('/songs/sheet.json');
      controller.setPracticeMode(PracticeModeEnum.live);
      expect(cursor.moving, isFalse);

      controller
        ..notePlayed(60)
        ..notePlayed(48);
      expect(cursor.moving, isTrue);
      expect(ready().live.inTime, 2);

      controller.advance(const Duration(milliseconds: 750));
      expect(ready().live.missed, {(1.0, 62)});
      expect(ready().step?.quarters, 2);

      controller.notePlayed(61);
      expect(ready().live.wrong, 1);
      expect(ready().wrongNotes, {61});
    },
  );

  group('given a song practised live with what is played drawn', () {
    List<ScoreTraceEntity> drawn() => traces.sheet.traces;
    late _FakeStopwatch silence;

    setUp(() async {
      await controller.load('/songs/sheet.json');
      controller.setPracticeMode(PracticeModeEnum.live);
      traces.silence = silence = _FakeStopwatch();
    });

    test(
      'when a key is held through half a beat, then let go '
      'then the line runs flat from where it was struck to where it ended',
      () {
        controller.notePlayed(60);
        controller.advance(const Duration(milliseconds: 250));
        expect(drawn().single.points.last, (0.5, 0.0));

        controller.noteReleased(60);

        expect(drawn().single.note, 60);
        expect(drawn().single.points, [(0.0, 0.0), (0.5, 0.0)]);
      },
    );

    test(
      'when the next note comes within a beat of letting go '
      'then the line runs on to it',
      () {
        controller
          ..notePlayed(60)
          ..noteReleased(60);
        silence.seconds = 0.4;
        controller
          ..advance(const Duration(milliseconds: 100))
          ..notePlayed(64);

        expect(drawn().single.points.map((p) => p.$2).toSet(), {0.0, 400.0});
      },
    );

    test(
      'when more than a beat goes by in silence '
      'then the line ends and the next note starts another',
      () {
        controller
          ..notePlayed(60)
          ..noteReleased(60);
        silence.seconds = 0.6;
        controller
          ..advance(const Duration(milliseconds: 16))
          ..notePlayed(64);

        expect(drawn().map((t) => t.note), [60, 64]);
      },
    );

    test(
      'when a note is struck while another is held '
      'then the line moves on to it and the held one goes on alone',
      () {
        controller
          ..notePlayed(60)
          ..notePlayed(67)
          ..noteReleased(60);

        expect(drawn(), hasLength(2));
        expect(drawn().first.note, 60);
        expect(drawn().first.points.map((p) => p.$2).toSet(), {0.0});
        expect(drawn().last.points.map((p) => p.$2).toSet(), {0.0, 700.0});
      },
    );

    test(
      'when the microphone hears it a little sharp '
      'then the line bends up by its cents',
      () {
        controller
          ..notePlayed(60)
          ..heard(
            HeardPitchEntity(
              frequency: 440 * math.pow(2, (60 - 69 + 0.3) / 12).toDouble(),
              note: 60,
              cents: 30,
            ),
          );

        expect(drawn().single.points.last.$2, closeTo(30, 1e-6));
      },
    );

    test('when practice starts over then the strokes are cleared', () {
      controller
        ..notePlayed(60)
        ..noteReleased(60)
        ..startOver();

      expect(drawn(), isEmpty);
    });

    test('when drawing is turned off then notes played draw nothing', () {
      controller
        ..setTrace(false)
        ..notePlayed(60);

      expect(drawn(), isEmpty);
    });
  });
}

class _FakeStopwatch implements Stopwatch {
  double seconds = 0;

  @override
  int get elapsedMicroseconds => (seconds * 1e6).round();

  @override
  void reset() {}

  @override
  void start() {}

  @override
  void stop() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
