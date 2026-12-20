import 'package:vaibe_piano/src/ui/instrument_view/components/instrument_view_component.dart';
import 'package:vaibe_piano/src/ui/shell/components/shell_frame_component.dart';

import 'dart:async';
import 'dart:ui' show FragmentProgram;

import 'package:vaibe_piano/src/ui/recommended_sound_fonts/controllers/recommended_sound_fonts_controller.dart';
import 'package:vaibe_piano/src/ui/recommended_sound_fonts/controllers/recommended_sound_fonts_store.dart';
import 'package:vaibe_piano/src/domain/dto/entities/shell/opened_file_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/shell/opened_file_kind_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_font_entity.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_font_preview_controller.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_font_preview_store.dart';
import 'package:vaibe_piano/src/external/stores/play_along_progress_store.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/synth_channel_entity.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:media_playback_components/media_playback_components.dart';
import 'package:vaibe_piano/src/ui/account/controllers/account_controller.dart';
import 'package:vaibe_piano/src/ui/levels/controllers/levels_controller.dart';
import 'package:vaibe_piano/src/ui/levels/controllers/levels_store.dart';
import 'package:vaibe_piano/src/ui/scoring/controllers/scoring_controller.dart';
import 'package:vaibe_piano/src/ui/scoring/controllers/scoring_store.dart';
import 'package:vaibe_piano/src/ui/account/controllers/account_store.dart';
import 'package:vaibe_piano/src/external/factories/sheet_writing_factory_impl.dart';
import 'package:vaibe_piano/src/ui/blank_sheet/controllers/blank_sheet_controller.dart';
import 'package:vaibe_piano/src/ui/blank_sheet/controllers/blank_sheet_cursor_store.dart';
import 'package:vaibe_piano/src/ui/blank_sheet/controllers/blank_sheet_store.dart';
import 'package:vaibe_piano/src/ui/instrument_view/piano/controllers/piano_store.dart';
import 'package:vaibe_piano/src/ui/instrument_view/violin/controllers/violin_store.dart';
import 'package:music_synth/music_synth.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:vaibe_piano/src/ui/instrument_view/piano/components/piano_keyboard_widget.dart';
import 'package:vaibe_piano/src/external/dto/models/fingering/fingering_score_model.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/song_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/domain/dto/entities/settings/note_naming_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/shell/screen_layout_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_control_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/recent_song_entity.dart';
import 'package:vaibe_piano/src/external/factories/play_along_notes_factory_impl.dart';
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
import 'package:vaibe_piano/src/ui/effects/controllers/note_effects_controller.dart';
import 'package:vaibe_piano/src/ui/effects/controllers/note_effects_store.dart';
import 'package:vaibe_piano/src/ui/midi_shortcuts/controllers/midi_shortcuts_controller.dart';
import 'package:vaibe_piano/src/ui/midi_shortcuts/controllers/midi_shortcuts_store.dart';
import 'package:vaibe_piano/src/ui/sound_presets/controllers/sound_presets_controller.dart';
import 'package:vaibe_piano/src/ui/sound_presets/controllers/sound_presets_store.dart';
import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_cursor_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_session_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_trace_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_recent_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_view_store.dart';
import 'package:vaibe_piano/src/ui/sound/components/sound_controls_component.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_chord_preview_controller.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_controller.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_store.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/held_notes_store.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/keys_held_store.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/note_trail_store.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/pitch_preset_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/local_files/local_folder_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/metronome/metronome_tick_sound_enum.dart';
import 'package:vaibe_piano/src/ui/about/controllers/about_controller.dart';
import 'package:vaibe_piano/src/ui/about/controllers/about_store.dart';
import 'package:vaibe_piano/src/ui/local_files/controllers/local_files_controller.dart';
import 'package:vaibe_piano/src/ui/local_files/controllers/local_files_store.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/shell_store.dart';
import 'package:vaibe_piano/src/ui/settings/controllers/settings_controller.dart';
import 'package:vaibe_piano/src/ui/settings/controllers/settings_store.dart';
import 'package:vaibe_piano/src/domain/dto/entities/settings/settings_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/levels/level_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_family_enum.dart';
import 'package:vaibe_piano/src/ui/input/components/held_notes_component.dart';
import 'package:vaibe_piano/src/ui/shell/pages/shell_page.dart';
import 'package:vaibe_piano/src/ui/practice/controllers/practice_controller.dart';

import 'package:vaibe_piano/src/ui/play_along/components/play_along_sheet_component.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_choice_controller.dart';

import '../../../fakes/fake_repositories.dart';
import '../../../fakes/fake_media_engine.dart';
import '../../../fixtures/play_along_controller_fixture.dart';
import '../../../fixtures/shell_controller_fixture.dart';
import '../../../fixtures/song_fixture.dart';

void main() {
  late FakeSynthRepository synth;
  late FakeSoundRepository sounds;
  late FakeOpenWithRepository openWith;
  late FakeSoundFontPreviewRepository soundFontPreview;
  late FakeBrowserRepository browser;
  late FakeSoundChoiceRepository choices;
  late FakeScoreAttemptRepository attempts;
  late FakeMetronomeRepository metronome;
  late FakeMidiShortcutRepository shortcuts;
  late FakeSongRepository songs;
  late FakeFingeringRepository fingerings;
  late FakeScreenViewRepository views;
  late FakeSettingsRepository settingsRepository;
  late FakeLocalFilesRepository localFiles;
  late FakeMicrophoneInputRepository microphone;
  late MediaPlayerStore previews;
  late FakeMediaEngine previewEngine;

  Future<void> pumpPage(
    WidgetTester tester, {
    NoteNamingEnum naming = NoteNamingEnum.letters,
    Size size = const Size(1600, 900),
    bool touchSized = false,
  }) async {
    synth = FakeSynthRepository();
    sounds = FakeSoundRepository();
    metronome = FakeMetronomeRepository();
    shortcuts = FakeMidiShortcutRepository();
    songs = FakeSongRepository();
    fingerings = FakeFingeringRepository();
    views = FakeScreenViewRepository();
    settingsRepository = FakeSettingsRepository()
      ..loaded = Result.success(SettingsEntity(naming: naming));
    final soundStore = SoundStore();
    final sound = SoundController(
      sounds,
      synth,
      store: soundStore,
      soundPresetsController: SoundPresetsController(
        FakeSoundPresetRepository(),
        store: SoundPresetsStore(),
      ),
      soundChoiceController: SoundChoiceController(
        choices = FakeSoundChoiceRepository(),
        synth,
        store: soundStore,
      ),
      chordPreviewController: SoundChordPreviewController(synth),
    );
    final playAlong = playAlongControllerFixture(
      songs,
      PlayAlongRepositoryImpl(store: PlayAlongProgressStore()),
      const PlayAlongNotesFactoryImpl(),
      FakeSelectionExportRepository(),
      fingerings,
      FakeSongPlaceRepository(),
      FakeSessionExportRepository(),
      store: PlayAlongStore(),
      cursor: PlayAlongCursorStore(),
      viewStore: PlayAlongViewStore(),
      recentStore: PlayAlongRecentStore(),
      traces: PlayAlongTraceStore(),
      session: PlayAlongSessionStore(),
      scoreView: ScoreViewController(
        store: ScoreViewStore(),
        playback: ScorePlaybackStore(),
      ),
    );
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppL10n.localizationsDelegates,
        supportedLocales: AppL10n.supportedLocales,
        home: ShellPage(
          controller: shellControllerFixture(
            views,
            store: ShellStore(),
            heldNotesStore: HeldNotesStore(),
            keysHeldStore: KeysHeldStore(),
            noteEffectsController: NoteEffectsController(
              (_) => Completer<FragmentProgram>().future,
              store: NoteEffectsStore(),
            ),
            previewPlayer: MediaPlayerController(
              store: previews = MediaPlayerStore(),
              engines: [previewEngine = FakeMediaEngine()],
            ),
            blankSheetController: BlankSheetController(
              const SheetWritingFactoryImpl(),
              FakeSessionExportRepository(),
              store: BlankSheetStore(),
              cursor: BlankSheetCursorStore(),
              scoreView: ScoreViewController(
                store: ScoreViewStore(),
                playback: ScorePlaybackStore(),
              ),
            ),
            noteTrailStore: NoteTrailStore(),
            pianoStore: PianoStore(touchSized: touchSized),
            violinStore: ViolinStore(),
            soundController: sound,
            microphoneInputController: MicrophoneInputController(
              microphone = FakeMicrophoneInputRepository(),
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
            playAlongController: playAlong,
            practiceController: PracticeController(
              soundController: sound,
              playAlongController: playAlong,
            ),
            levelsController: LevelsController(
              FakeLevelRepository(attempts = FakeScoreAttemptRepository()),
              store: LevelsStore(),
            ),
            scoringController: ScoringController(
              attempts,
              store: ScoringStore(),
            ),
            localFilesController: LocalFilesController(
              localFiles = FakeLocalFilesRepository(),
              FakeFileManagerRepository(),
              store: LocalFilesStore(),
            ),
            aboutController: AboutController(
              FakeAppInfoRepository(),
              store: AboutStore(),
            ),
            accountController: AccountController(
              FakeAccountRepository(),
              store: AccountStore(),
            ),
            settingsController: SettingsController(
              settingsRepository,
              store: SettingsStore(),
            ),
            openWith: openWith = FakeOpenWithRepository(),
            soundFontPreviewController: SoundFontPreviewController(
              soundFontPreview = FakeSoundFontPreviewRepository(),
              synth,
              store: SoundFontPreviewStore(),
            ),
            recommendedSoundFontsController: RecommendedSoundFontsController(
              FakeRecommendedSoundFontsRepository(),
              browser = FakeBrowserRepository(),
              store: RecommendedSoundFontsStore(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openPractice(WidgetTester tester, [Finder? at]) async {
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
      await tester.pump(const Duration(seconds: 2));
    }
  }

  Future<void> openSettings(WidgetTester tester, String section) async {
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, section));
    await tester.pumpAndSettle();
  }

  testWidgets('given a sound ready '
      'when it opens '
      'then it tells the sound and the output, with nothing over the keys '
      'to come and go as notes are played', (tester) async {
    await pumpPage(tester);

    expect(find.text('Synth piano'), findsOneWidget);
    expect(find.text('System default'), findsOneWidget);
    expect(
      tester.widget<HeldNotesComponent>(find.byType(HeldNotesComponent)).notes,
      isEmpty,
    );
    expect(find.textContaining('Use A–;'), findsNothing);
  });

  testWidgets('given an organ picked '
      'when it is still loading, then loaded '
      'then the status bar says so, and then only its name', (tester) async {
    const organ = SoundEntity(
      id: 'sf2:19',
      name: 'Church Organ',
      family: SoundFamilyEnum.organ,
    );
    await pumpPage(tester);
    final store = tester
        .widget<ShellPage>(find.byType(ShellPage))
        .controller
        .soundController
        .store;
    final ready = store.state as SoundStoreSuccessState;
    final channel = ready.channel(SynthChannelEntity.input);

    store.state = ready.withChannel(
      SynthChannelEntity.input,
      channel.copyWith(loadingSound: organ),
    );
    await tester.pump();
    expect(find.text('Loading Church Organ…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    store.state = ready.withChannel(
      SynthChannelEntity.input,
      channel.copyWith(sound: organ),
    );
    await tester.pump();
    expect(find.text('Church Organ'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('given the levels '
      'when one is previewed and the dialog closed '
      'then it plays from its own file without opening, and stops', (
    tester,
  ) async {
    await pumpPage(tester);
    await tester.tap(find.byTooltip('Levels'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Play a preview'));
    await tester.pump();
    expect(LevelEntity.fileOf(previewEngine.opened.single), 'fixture.musicxml');
    expect(previews.playing, isTrue);
    expect(songs.levels, isEmpty);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(previews.media, isNull);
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
    expect(find.byType(HeldNotesComponent), findsOneWidget);
    expect(views.saved.map((v) => v.layout), [
      ScreenLayoutEnum.song,
      ScreenLayoutEnum.instrument,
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

    expect((synth.performed.single as NoteOnEvent).note, 60);
    expect(find.text('C4'), findsNWidgets(2));

    await tester.sendKeyUpEvent(
      LogicalKeyboardKey.keyA,
      physicalKey: PhysicalKeyboardKey.keyA,
    );
    expect(synth.performed.last, isA<NoteOffEvent>());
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
      'and the sound in the status bar opens the settings, its presets '
      'above its controls', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.byType(Slider), findsNothing);
    expect(find.text('Practice'), findsNothing);

    await tester.tap(find.widgetWithIcon(TextButton, Icons.piano));
    await tester.pumpAndSettle();
    expect(find.text('Sound controls'), findsNothing);
    expect(find.byType(Slider), findsWidgets);
    expect(
      tester.getBottomLeft(find.text('Presets')).dy,
      lessThan(tester.getTopLeft(find.byType(Slider).first).dy),
    );

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsNothing);
  });

  testWidgets('given a sound ready '
      'when the output in the status bar is tapped '
      'then the settings dialog offers the account, a guest at first, and the '
      'output device, kept for next time', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.text('System default'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Where each thing is heard'), findsOneWidget);
    expect(find.text('Same as everything'), findsNWidgets(3));
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.text('Guest'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsNothing);
  });

  testWidgets('given a song picked '
      'when it opens '
      'then its sheet shows and its notes wait to be played', (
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
    expect(find.byType(HeldNotesComponent), findsNothing);

    expect(
      find.widgetWithText(SynthTrackCardWidget, 'Piano'),
      findsOneWidget,
    );
    expect(find.widgetWithText(SynthTrackCardWidget, 'Drums'), findsOneWidget);
    expect(find.text('6 notes'), findsOneWidget);

    await openPractice(tester, find.widgetWithText(CheckboxListTile, 'Piano'));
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
    expect(find.byType(HeldNotesComponent), findsOneWidget);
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

  testWidgets('given middle C held '
      'when do re mi is picked in the settings '
      'then every note shown is named Do, and that is kept', (tester) async {
    await pumpPage(tester);
    await tester.sendKeyDownEvent(
      LogicalKeyboardKey.keyA,
      physicalKey: PhysicalKeyboardKey.keyA,
    );
    await tester.pump();
    expect(find.text('C4'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Do Re Mi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Do4'), findsNWidgets(2));
    expect(find.text('C4'), findsNothing);
    expect(settingsRepository.saved, [
      const SettingsEntity(naming: NoteNamingEnum.solfege),
    ]);
  });

  testWidgets('given do re mi kept from before '
      'when the app opens with a song '
      'then the sheet names its notes Do Re Mi, with no choice of its own', (
    tester,
  ) async {
    await pumpPage(tester, naming: NoteNamingEnum.solfege);
    songs
      ..picked = const Result.success('/songs/sheet.json')
      ..song = Result.success(songFixture());
    await tester.tap(find.byTooltip('Open a song'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byTooltip('Sheet'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.widgetWithText(FilterChip, 'Note names'));
    await tester.pump();

    expect(find.text('Do Re Mi'), findsNothing);
    final sheet = tester.widget<PlayAlongSheetComponent>(
      find.byType(PlayAlongSheetComponent),
    );
    expect(
      sheet.scoreView.store.options.noteNames,
      ['Do', 'Re', 'Mi', 'Fa', 'Sol', 'La', 'Si'],
    );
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

  testWidgets('given a recent song '
      'when its preview is played and the drawer closed '
      'then it plays without opening the song, and stops', (tester) async {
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
    songs.loaded.clear();
    await tester.tap(find.byTooltip('Recent songs'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Play a preview'));
    await tester.pump();
    expect(previewEngine.opened, ['/songs/sheet.json']);
    expect(previews.playing, isTrue);
    expect(songs.loaded, isEmpty);

    await tester.tapAt(const Offset(1500, 450));
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsNothing);
    expect(previews.media, isNull);
  });

  testWidgets('given the settings open '
      'when the cathedral organ preset is picked '
      'then every control is set, touch no longer counts and the room is '
      'a full reverb', (tester) async {
    await pumpPage(tester);
    await openSettings(tester, 'Instruments');
    await tester.tap(find.text('Presets'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cathedral organ'));
    await tester.pumpAndSettle();

    expect(find.text('Velocity 0%'), findsOneWidget);
    expect(find.text('Reverb 100%'), findsOneWidget);
    expect(
      synth.performed.whereType<ControlChangeEvent>().map((c) => c.control),
      containsAll(SoundControlEnum.values),
    );
  });

  testWidgets('given a song open '
      'when the sound follows the instrument, then is a custom one '
      'then its controls are always in the settings, and can be changed only '
      'when custom, while the instrument keeps its own in a dialog', (
    tester,
  ) async {
    await pumpPage(tester);
    songs
      ..picked = const Result.success('/songs/sheet.json')
      ..song = Result.success(songFixture());
    await tester.tap(find.byTooltip('Open a song'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final controls = find.byType(SoundControlsComponent);
    bool canChange() =>
        tester.widget<SoundControlsComponent>(controls).onControl != null;

    // The cursor never rests with a song open, so nothing settles.
    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    await tap(find.byTooltip('Settings'));
    await tap(find.widgetWithText(ListTile, 'Instruments'));
    await tap(find.text('Selected instrument'));
    expect((controls.evaluate().length, canChange()), (1, false));
    await tap(find.text('Presets'));
    expect(find.text('Cathedral organ'), findsNothing);

    await tap(find.text('Custom'));
    expect((controls.evaluate().length, canChange()), (1, true));
    await tap(find.byTooltip('Close'));
    expect(controls, findsNothing);

    await tap(find.text('Sound controls').first);
    expect(canChange(), isTrue);
    expect(
      tester.getBottomLeft(find.text('Presets')).dy,
      lessThan(tester.getTopLeft(controls).dy),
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
          score: FingeringScoreModel(plain.score, {
            FingeringScoreModel.key(
              0,
              0,
              plain.score.staves[0].measures[0][0].notes.single,
            ): '1',
          }).toScore(),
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

  testWidgets('given a song open '
      'when its sheet is at the top '
      'then its first line is below the buttons over it', (tester) async {
    await pumpPage(tester);
    songs
      ..picked = const Result.success('/songs/sheet.json')
      ..song = Result.success(songFixture());
    await tester.tap(find.byTooltip('Open a song'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      tester.getTopLeft(find.byType(ScoreView)).dy,
      greaterThanOrEqualTo(
        tester.getBottomLeft(find.byTooltip('Export what was played')).dy,
      ),
    );
  });

  testWidgets('given a song open '
      'when the practice panel opens '
      'then how to practise comes first, without scrolling, and live shows '
      'the score', (tester) async {
    await pumpPage(tester);
    songs
      ..picked = const Result.success('/songs/sheet.json')
      ..song = Result.success(songFixture());
    await tester.tap(find.byTooltip('Open a song'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await openPractice(tester);

    expect(tester.getBottomLeft(find.text('Live')).dy, lessThan(300));
    expect(find.text('Score'), findsNothing);

    await tester.tap(find.text('Live'));
    await tester.pump();

    expect(find.text('Score'), findsOneWidget);
    expect(find.text('Play the first note to start.'), findsOneWidget);
  });

  testWidgets('given the levels '
      'when one is played to its end, its best so far '
      'then the attempt is saved by itself, and the level has its stars', (
    tester,
  ) async {
    await pumpPage(tester);
    songs.song = Result.success(songFixture());
    await tester.tap(find.byTooltip('Levels'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 3 stars'), findsOneWidget);
    await tester.tap(find.text('Level song'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(songs.levels.single.id, 'fixture');

    final sheetBefore = tester.getRect(find.byType(PlayAlongSheetComponent));
    tester.widget<ShellPage>(find.byType(ShellPage)).controller
      ..pressKey(60)
      ..releaseKey(60)
      ..pressKey(48)
      ..releaseKey(48);
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(
      tester.getRect(find.byType(PlayAlongSheetComponent)),
      sheetBefore,
    );
    expect(
      find.text('Score 17 · 2 played · 4 missed · 0 wrong'),
      findsOneWidget,
    );
    expect(attempts.attempts['level:fixture']!.single.score, 17);

    await openPractice(tester);
    expect(find.text('2 played · 4 missed · 0 wrong'), findsWidgets);
    expect(find.text('New best: saved'), findsOneWidget);
    await tester.tap(find.byTooltip('Levels'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Now: level 1, Level song'), findsOneWidget);
    expect(find.text('Best 17'), findsWidgets);
  });

  testWidgets('given a preset picked '
      'when a knob is turned since '
      'then the sound section tells the preset, and that it was edited', (
    tester,
  ) async {
    await pumpPage(tester);
    final sound = tester
        .widget<ShellPage>(find.byType(ShellPage))
        .controller
        .soundController;
    await tester.tap(find.widgetWithIcon(TextButton, Icons.piano));
    await tester.pumpAndSettle();
    expect(find.text('No preset'), findsOneWidget);

    sound.applyPreset(
      SynthChannelEntity.input,
      sound.soundPresetsController.store.presets[3],
    );
    await tester.pump();
    expect(find.text('Preset: Cathedral organ'), findsOneWidget);

    sound.setControl(SynthChannelEntity.input, SoundControlEnum.reverb, 0.2);
    await tester.pump();
    expect(find.text('Preset: Cathedral organ (edited)'), findsOneWidget);
    expect(choices.kept!.preset, 'built_in:cathedralOrgan');
  });

  testWidgets('given the settings open '
      'when each section is picked from the list '
      'then it shows what is its own, and practice keeps only the song', (
    tester,
  ) async {
    await pumpPage(tester);
    await openPractice(tester);
    for (final gone in ['Input', 'Sound', 'Hot keys']) {
      expect(find.text(gone), findsNothing);
    }

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    for (final (section, shown) in [
      ('Account', 'Guest'),
      ('General', 'Quick start'),
      ('Metronome', 'Cowbell'),
      ('Hot keys', 'Add a sound'),
      ('Instruments', 'My sound'),
      ('Input', 'Computer keyboard'),
      ('Sound', 'SoundFont files'),
      ('Local files', 'Saved data'),
      ('About', 'Version 1.2.3 (4)'),
    ]) {
      await tester.tap(find.widgetWithText(ListTile, section));
      await tester.pumpAndSettle();
      expect(find.text(shown), findsOneWidget, reason: section);
    }
  });

  testWidgets('given the inputs '
      'when the computer keyboard is switched off and pitch detection on '
      'then its keys play nothing more, and the microphone is heard', (
    tester,
  ) async {
    await pumpPage(tester);
    Future<void> press() async {
      await tester.sendKeyEvent(
        LogicalKeyboardKey.keyA,
        physicalKey: PhysicalKeyboardKey.keyA,
      );
      await tester.pump();
    }

    await openSettings(tester, 'Input');
    await press();
    expect(synth.performed.whereType<NoteOnEvent>(), hasLength(1));

    await tester.tap(find.widgetWithText(SwitchListTile, 'Computer keyboard'));
    await tester.tap(find.widgetWithText(SwitchListTile, 'Pitch detection'));
    // The note played rises on a real clock, which the test's does not move.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await press();

    expect(synth.performed.whereType<NoteOnEvent>(), hasLength(1));
    expect(microphone.isWatched, isTrue);
    expect(settingsRepository.saved.last.computerKeyboard, isFalse);
    expect(settingsRepository.saved.last.microphone, isTrue);
  });

  testWidgets('given pitch detection '
      'when a preset is picked, then its fine tuning changed '
      'then the preset is marked, and afterwards it is custom', (tester) async {
    await pumpPage(tester);
    await openSettings(tester, 'Input');
    bool picked(String name) => tester
        .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, name))
        .selected;
    expect(picked('One note'), isTrue);

    await tester.ensureVisible(find.text('Piano chords'));
    await tester.tap(find.text('Piano chords'));
    await tester.pumpAndSettle();
    expect((picked('One note'), picked('Piano chords')), (false, true));
    expect(microphone.used, PitchPresetEnum.pianoChords.settings);

    final pitch = tester
        .widget<ShellPage>(find.byType(ShellPage))
        .controller
        .microphoneInputController;
    await pitch.setPitchSettings(
      PitchPresetEnum.pianoChords.settings.copyWith(maxNotes: 4),
    );
    await tester.pumpAndSettle();
    expect((picked('Piano chords'), picked('Custom')), (false, true));
  });

  testWidgets('given the metronome settings '
      'when a sound is heard before it is picked '
      'then nothing is set, and leaving the section stops it', (tester) async {
    await pumpPage(tester);
    await openSettings(tester, 'Metronome');

    await tester.tap(find.byTooltip('Listen to Cowbell'));
    await tester.pump();
    expect(metronome.running, isTrue);
    expect(
      metronome.started.single.tickSound,
      MetronomeTickSoundEnum.cowbell,
    );
    expect(metronome.saved.tickSound, MetronomeTickSoundEnum.click);
    expect(find.byTooltip('Stop'), findsOneWidget);

    await tester.tap(find.widgetWithText(ListTile, 'General'));
    await tester.pumpAndSettle();
    expect(metronome.running, isFalse);
  });

  testWidgets('given the local files '
      'when a folder is opened '
      'then it tells where each is, and that one opens', (tester) async {
    await pumpPage(tester);
    await openSettings(tester, 'Local files');
    expect(find.text('/home/player/soundFonts'), findsOneWidget);

    await tester.tap(find.text('Open folder').at(1));
    await tester.pumpAndSettle();

    expect(localFiles.opened, [LocalFolderEnum.soundFonts]);
  });

  testWidgets('given a SoundFont in use and another used before '
      'when the Sound section is open '
      'then the synth piano is always ticked, one SoundFont beside it, and '
      'unticking that one leaves only the synth piano', (tester) async {
    const jeux = SoundFontEntity('/fonts/jeux14.sf2');
    const fluid = SoundFontEntity('/fonts/fluid_r3_gm.sf2');

    await pumpPage(tester);
    sounds
      ..soundFonts = [fluid, jeux]
      ..soundsOfSoundFont = const Result.success([
        SoundEntity(id: 'sf2:0', name: 'Organ', family: SoundFamilyEnum.organ),
        SoundEntity.synthPiano,
      ]);
    await tester
        .widget<ShellPage>(find.byType(ShellPage))
        .controller
        .soundController
        .openSoundFont(jeux);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Sound'));
    await tester.pumpAndSettle();

    CheckboxListTile tile(String title) => tester.widget(
      find.widgetWithText(CheckboxListTile, title),
    );

    expect(tile('Built-in synth piano').value, isTrue);
    expect(tile('Built-in synth piano').onChanged, isNull);
    expect(tile('jeux14.sf2').value, isTrue);
    expect(tile('fluid_r3_gm.sf2').value, isFalse);

    await tester.tap(find.widgetWithText(CheckboxListTile, 'jeux14.sf2'));
    await tester.pumpAndSettle();

    expect(sounds.closedSoundFonts, 1);
    expect(tile('jeux14.sf2').value, isFalse);
    expect(tile('Built-in synth piano').value, isTrue);
  });

  testWidgets('given the app running '
      'when a SoundFont is opened with it '
      'then a dialog shows its sounds and size, a sound held is heard, and '
      'adding it uses it', (tester) async {
    await pumpPage(tester);
    soundFontPreview.sounds = const Result.success([
      SoundEntity(id: 'sf2:0', name: 'Organ', family: SoundFamilyEnum.organ),
    ]);

    openWith.send(
      const OpenedFileEntity(
        path: '/downloads/jeux14.sf2',
        kind: OpenedFileKindEnum.soundFont,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('jeux14.sf2'), findsOneWidget);
    expect(find.text('1 sound · 3.0 MB'), findsOneWidget);

    final gesture = await tester.startGesture(
      tester.getCenter(find.widgetWithText(ListTile, 'Organ')),
    );
    await tester.pumpAndSettle();

    expect(
      synth.performedBy(SynthChannelEntity.preview),
      everyElement(isA<NoteOnEvent>()),
    );
    expect(synth.performedBy(SynthChannelEntity.preview), isNotEmpty);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(synth.released, contains(SynthChannelEntity.preview));

    await tester.tap(find.text('Add and use'));
    await tester.pumpAndSettle();

    expect(find.text('Add and use'), findsNothing);
    expect(sounds.opened, [const SoundFontEntity('/downloads/jeux14.sf2')]);
    expect(soundFontPreview.closes, greaterThanOrEqualTo(1));
  });

  testWidgets('given the settings '
      'when Sound is picked '
      'then the recommended SoundFonts show, and one opens its website', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Sound'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('GeneralUser GS'),
      200,
      scrollable: find.byType(Scrollable).last,
    );

    expect(find.text('Recommended SoundFonts'), findsOneWidget);
    expect(find.text('A light General MIDI SoundFont.'), findsOneWidget);

    await tester.tap(find.text('GeneralUser GS'));
    await tester.pumpAndSettle();

    expect(browser.opened, ['https://example.com/generaluser']);
  });

  testWidgets('given a phone held sideways '
      'when the shell shows, a song opens and the panel beside it is tapped '
      'then two octaves of keys show, nothing overflows, the playback panel '
      'covers the song and the tap closes it', (tester) async {
    await pumpPage(tester, size: const Size(640, 360), touchSized: true);
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.byTooltip('An octave higher'), findsOneWidget);

    songs
      ..picked = const Result.success('/songs/sheet.json')
      ..song = Result.success(songFixture());
    await tester.tap(find.byTooltip('Open a song'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.byType(ShellFrameComponent)).width,
      640,
    );
    expect(find.byTooltip('Close the playback panel'), findsOneWidget);

    await tester.tapAt(const Offset(600, 200));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byTooltip('Close the playback panel'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('given a phone held sideways '
      'when the arrow under the keys is tapped '
      'then the keys an octave higher show', (tester) async {
    await pumpPage(tester, size: const Size(780, 360), touchSized: true);
    await tester.pump(const Duration(milliseconds: 300));

    final store = tester
        .widget<InstrumentViewComponent>(find.byType(InstrumentViewComponent))
        .pianoStore;
    final before = store.span;

    await tester.tap(find.byTooltip('An octave higher'));
    await tester.pump();

    expect(store.span, before.movedBy(7));
  });

  testWidgets('given a computer '
      'when the shell shows '
      'then all 88 keys show, with no keys to move', (tester) async {
    await pumpPage(tester);

    expect(find.byTooltip('An octave higher'), findsNothing);
  });
}
