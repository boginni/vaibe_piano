import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:music_synth/music_synth.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:vaibe_piano/src/ui/instrument_view/components/piano_keyboard_widget.dart';
import 'package:vaibe_piano/src/external/dto/models/fingering/fingering_score_model.dart';
import 'package:vaibe_piano/src/domain/dto/entities/song_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/domain/dto/entities/practice_layout_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound_control_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/recent_song_entity.dart';
import 'package:vaibe_piano/src/external/repositories/play_along_repository_impl.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/audio_output_controller.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/audio_output_store.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/microphone_input_controller.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/microphone_input_store.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/microphone_tuner_store.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/midi_input_controller.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/midi_input_store.dart';
import 'package:vaibe_piano/src/ui/metronome/controllers/metronome_controller.dart';
import 'package:vaibe_piano/src/ui/metronome/controllers/metronome_store.dart';
import 'package:vaibe_piano/src/ui/midi_shortcuts/controllers/midi_shortcuts_controller.dart';
import 'package:vaibe_piano/src/ui/midi_shortcuts/controllers/midi_shortcuts_store.dart';
import 'package:vaibe_piano/src/ui/sound_presets/controllers/sound_presets_controller.dart';
import 'package:vaibe_piano/src/ui/sound_presets/controllers/sound_presets_store.dart';
import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_controller.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_cursor_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_trace_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_recent_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_view_store.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_controller.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_store.dart';
import 'package:vaibe_piano/src/ui/practice/controllers/held_notes_store.dart';
import 'package:vaibe_piano/src/ui/practice/controllers/note_trail_store.dart';
import 'package:vaibe_piano/src/ui/practice/controllers/practice_controller.dart';
import 'package:vaibe_piano/src/ui/practice/controllers/practice_view_store.dart';
import 'package:vaibe_piano/src/ui/practice/pages/practice_page.dart';

import 'package:vaibe_piano/src/ui/play_along/components/play_along_sheet_component.dart';

import '../../../fakes/fake_repositories.dart';
import '../../../fixtures/song_fixture.dart';

void main() {
  late FakeSynthRepository synth;
  late FakeMetronomeRepository metronome;
  late FakeMidiShortcutRepository shortcuts;
  late FakeSongRepository songs;
  late FakeFingeringRepository fingerings;
  late FakePracticeViewRepository views;

  Future<void> pumpPage(WidgetTester tester) async {
    synth = FakeSynthRepository();
    metronome = FakeMetronomeRepository();
    shortcuts = FakeMidiShortcutRepository();
    songs = FakeSongRepository();
    fingerings = FakeFingeringRepository();
    views = FakePracticeViewRepository();
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppL10n.localizationsDelegates,
        supportedLocales: AppL10n.supportedLocales,
        home: PracticePage(
          controller: PracticeController(
            views,
            viewStore: PracticeViewStore(),
            heldNotesStore: HeldNotesStore(),
            noteTrailStore: NoteTrailStore(),
            soundController: SoundController(
              FakeSoundRepository(),
              synth,
              store: SoundStore(),
              soundPresetsController: SoundPresetsController(
                FakeSoundPresetRepository(),
                store: SoundPresetsStore(),
              ),
            ),
            microphoneInputController: MicrophoneInputController(
              FakeMicrophoneInputRepository(),
              store: MicrophoneInputStore(),
              tunerStore: MicrophoneTunerStore(),
            ),
            midiInputController: MidiInputController(
              FakeMidiInputRepository(),
              store: MidiInputStore(),
            ),
            audioOutputController: AudioOutputController(
              FakeAudioOutputRepository(),
              store: AudioOutputStore(),
            ),
            metronomeController: MetronomeController(
              metronome,
              store: MetronomeStore(),
            ),
            midiShortcutsController: MidiShortcutsController(
              shortcuts,
              store: MidiShortcutsStore(),
            ),
            playAlongController: PlayAlongController(
              songs,
              PlayAlongRepositoryImpl(),
              FakeSelectionExportRepository(),
              fingerings,
              FakeSongPlaceRepository(),
              store: PlayAlongStore(),
              cursor: PlayAlongCursorStore(),
              viewStore: PlayAlongViewStore(),
              recentStore: PlayAlongRecentStore(),
              traces: PlayAlongTraceStore(),
              scoreView: ScoreViewController(
                store: ScoreViewStore(),
                playback: ScorePlaybackStore(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openSettings(WidgetTester tester, [Finder? at]) async {
    await tester.tap(find.byTooltip('Practice'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    if (at != null) {
      await tester.scrollUntilVisible(
        at,
        200,
        scrollable: find
            .descendant(
              of: find.byType(SingleChildScrollView).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(at);
      // Until the scroll stops: a menu opened while it moves would shut.
      await tester.pump(const Duration(seconds: 2));
    }
  }

  testWidgets('given a sound ready '
      'when it opens '
      'then it explains how to play', (tester) async {
    await pumpPage(tester);

    expect(find.text('Click the keys below.'), findsOneWidget);
    expect(find.textContaining('Use A–;'), findsOneWidget);
    // The player's sound, then the output.
    expect(find.text('Synth piano'), findsOneWidget);
    expect(find.text('System default'), findsOneWidget);
  });

  testWidgets('given a song open above the keyboard '
      'when the layout is set to the song only, then the instrument only '
      'then the keyboard goes, then the song does, and that is kept', (
    tester,
  ) async {
    await pumpPage(tester);
    songs
      ..picked = const Result.success('/songs/sheet.json')
      ..song = Result.success(songFixture());
    await tester.tap(find.byTooltip('Open a song'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(PianoKeyboardWidget), findsOneWidget);
    expect(find.text('Fixture'), findsOneWidget);

    await tester.tap(find.byTooltip('View'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Song only'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(PianoKeyboardWidget), findsNothing);
    expect(find.byType(PlayAlongSheetComponent), findsOneWidget);

    await tester.tap(find.text('Instrument only'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(PianoKeyboardWidget), findsOneWidget);
    expect(find.byType(PlayAlongSheetComponent), findsNothing);
    expect(find.text('Click the keys below.'), findsOneWidget);
    expect(views.saved.map((v) => v.layout), [
      PracticeLayoutEnum.song,
      PracticeLayoutEnum.instrument,
    ]);
  });

  testWidgets('given a sound ready '
      'when A is pressed on the computer keyboard '
      'then middle C plays and is shown', (tester) async {
    await pumpPage(tester);

    await tester.sendKeyDownEvent(
      LogicalKeyboardKey.keyA,
      physicalKey: PhysicalKeyboardKey.keyA,
    );
    await tester.pump();

    expect((synth.performed.single as NoteOn).note, 60);
    // Large in the middle, and in the status bar.
    expect(find.text('C4'), findsNWidgets(2));

    await tester.sendKeyUpEvent(
      LogicalKeyboardKey.keyA,
      physicalKey: PhysicalKeyboardKey.keyA,
    );
    expect(synth.performed.last, isA<NoteOff>());
  });

  testWidgets('given a sound ready '
      'when M is pressed '
      'then the metronome starts', (tester) async {
    await pumpPage(tester);

    await tester.sendKeyDownEvent(
      LogicalKeyboardKey.keyM,
      physicalKey: PhysicalKeyboardKey.keyM,
    );
    await tester.pump();

    expect(metronome.running, isTrue);
    expect(find.byTooltip('Stop metronome (M)'), findsNothing);

    await tester.tap(find.byTooltip('Metronome'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Stop metronome (M)'), findsOneWidget);
  });

  testWidgets('given a sound ready '
      'when it opens '
      'then the metronome and the settings are shut away, '
      'the sound in the status bar opens the settings, and its controls '
      'open in a dialog', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.byType(Slider), findsNothing);
    expect(find.text('Practice'), findsNothing);

    await tester.tap(find.widgetWithIcon(TextButton, Icons.piano));
    await tester.pumpAndSettle();
    // The controls wait in a dialog.
    expect(find.byType(Slider), findsNothing);
    await tester.tap(find.text('Sound controls'));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsWidgets);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close the practice panel'));
    await tester.pumpAndSettle();
    expect(find.text('Sound controls'), findsNothing);
  });

  testWidgets('given a sound ready '
      'when the output in the status bar is tapped '
      'then the settings dialog offers the output device, kept for next time', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.text('System default'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Output device'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Output device'), findsNothing);
  });

  testWidgets('given a song picked '
      'when it opens '
      'then its sheet replaces the hint and its notes wait to be played', (
    tester,
  ) async {
    await pumpPage(tester);
    songs
      ..picked = const Result.success('/songs/sheet.json')
      ..song = Result.success(songFixture());

    await tester.tap(find.byTooltip('Open a song'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(songs.loaded, ['/songs/sheet.json']);
    expect(find.text('Fixture'), findsOneWidget);
    expect(find.text('Click the keys below.'), findsNothing);

    // The playback panel has a card per instrument with pitches: not the
    // drums.
    expect(
      find.widgetWithText(SynthTrackCardWidget, 'Piano'),
      findsOneWidget,
    );
    expect(find.widgetWithText(SynthTrackCardWidget, 'Drums'), findsNothing);
    expect(find.text('6 notes'), findsOneWidget);

    // The practice panel ticks the parts you play.
    await openSettings(tester, find.widgetWithText(CheckboxListTile, 'Piano'));
    expect(find.widgetWithText(CheckboxListTile, 'Drums'), findsNothing);
    expect(
      tester
          .widget<CheckboxListTile>(
            find.widgetWithText(CheckboxListTile, 'Piano'),
          )
          .value,
      isTrue,
    );

    await tester.tap(find.byTooltip('Close the song'));
    await tester.pump();
    expect(find.text('Click the keys below.'), findsOneWidget);
    expect(find.text('Your parts'), findsNothing);
  });

  testWidgets('given no song open '
      'when the view panel opens '
      'then the layouts name the notes played, and there is no song to show', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.byTooltip('View'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Notes played and instrument'), findsOneWidget);
    expect(find.text('Notes played only'), findsOneWidget);
    expect(find.text('Song shown as'), findsNothing);
  });

  testWidgets('given a song open '
      'when note names are turned on '
      'then the choice of letters or do re mi appears', (tester) async {
    await pumpPage(tester);
    songs
      ..picked = const Result.success('/songs/sheet.json')
      ..song = Result.success(songFixture());
    await tester.tap(find.byTooltip('Open a song'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Do Re Mi'), findsNothing);

    await tester.tap(find.byTooltip('Sheet'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.widgetWithText(FilterChip, 'Note names'));
    await tester.pump();

    expect(find.text('C D E'), findsOneWidget);
    expect(find.text('Do Re Mi'), findsOneWidget);
  });

  testWidgets('given a song open '
      'when Ctrl + is pressed '
      'then the sheet zooms in, and no note plays', (tester) async {
    await pumpPage(tester);
    songs
      ..picked = const Result.success('/songs/sheet.json')
      ..song = Result.success(songFixture());
    await tester.tap(find.byTooltip('Open a song'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byTooltip('Sheet'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('100%'), findsOneWidget);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.equal);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();

    expect(find.text('125%'), findsOneWidget);
    expect(synth.performed, isEmpty);
  });

  testWidgets('given a song opened before '
      'when it is picked from the recent songs '
      'then it opens, and the start screen never lists them', (tester) async {
    await pumpPage(tester);
    songs
      ..recentSongs = [
        RecentSongEntity(
          path: '/songs/sheet.json',
          title: 'Fixture',
          openedAt: DateTime(2026),
        ),
      ]
      ..picked = const Result.success('/songs/sheet.json')
      ..song = Result.success(songFixture());
    await tester.tap(find.byTooltip('Open a song'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byTooltip('Close the song'));
    await tester.pumpAndSettle();
    expect(find.text('/songs'), findsNothing);

    await tester.tap(find.byTooltip('Recent songs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('/songs'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(songs.loaded, ['/songs/sheet.json', '/songs/sheet.json']);
    expect(find.text('Fixture'), findsOneWidget);
    expect(find.byType(Drawer), findsNothing);
  });

  testWidgets('given the settings open '
      'when the cathedral organ preset is picked '
      'then the reverb goes past 100%', (tester) async {
    await pumpPage(tester);
    await openSettings(tester, find.text('Sound controls'));
    await tester.tap(find.text('Sound controls'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Presets'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Presets'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cathedral organ'));
    await tester.pumpAndSettle();

    expect(find.text('Reverb 170%'), findsOneWidget);
    expect(
      synth.performed.whereType<ControlChange>().map((c) => c.control),
      containsAll(SoundControlEnum.values),
    );
  });

  testWidgets('given a song with fingering on its first note '
      'when fingering is hidden, then cleared '
      'then the key loses its finger, and clearing asks first', (tester) async {
    await pumpPage(tester);
    final plain = songFixture();
    songs
      ..picked = const Result.success('/songs/sheet.json')
      ..song = Result.success(
        SongEntity(
          title: plain.title,
          timing: plain.timing,
          score: FingeringScoreModel.apply(plain.score, {
            FingeringScoreModel.key(
              0,
              0,
              plain.score.staves[0].measures[0][0].notes.single,
            ): '1',
          }),
        ),
      );
    await tester.tap(find.byTooltip('Open a song'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    PianoKeyboardWidget keyboard() =>
        tester.widget(find.byType(PianoKeyboardWidget));
    expect(keyboard().fingers, {60: '1'});

    await tester.tap(find.byTooltip('Sheet'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.widgetWithText(FilterChip, 'Fingering'));
    await tester.pump();
    expect(keyboard().fingers, isEmpty);

    await tester.tap(find.byTooltip('Clear fingering'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(fingerings.cleared, 0);
    await tester.tap(find.widgetWithText(FilledButton, 'Clear'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(fingerings.cleared, 1);
  });
}
