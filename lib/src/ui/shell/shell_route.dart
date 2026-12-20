import 'package:flutter/foundation.dart';

import '../../domain/dto/entities/play_along/precision_entity.dart';
import '../instrument_view/piano/controllers/piano_controller.dart';

import 'dart:ui' show FragmentProgram;

import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';
import 'package:sheet_music/sheet_music.dart';

import '../about/controllers/about_controller.dart';
import '../sound/controllers/sound_font_preview_controller.dart';
import '../sound/controllers/sound_font_preview_store.dart';
import 'controllers/shell_sound_font_controller.dart';
import '../recommended_sound_fonts/controllers/recommended_sound_fonts_controller.dart';
import '../recommended_sound_fonts/controllers/recommended_sound_fonts_store.dart';
import '../about/controllers/about_store.dart';
import '../account/controllers/account_controller.dart';
import '../account/controllers/account_store.dart';
import '../app/app_dependencies.dart';
import '../blank_sheet/controllers/blank_sheet_controller.dart';
import '../blank_sheet/controllers/blank_sheet_cursor_store.dart';
import '../blank_sheet/controllers/blank_sheet_store.dart';
import '../effects/controllers/note_effects_controller.dart';
import '../effects/controllers/note_effects_store.dart';
import '../devices/controllers/audio_output_controller.dart';
import '../devices/controllers/audio_output_store.dart';
import '../devices/controllers/microphone_input_controller.dart';
import '../devices/controllers/microphone_input_store.dart';
import '../devices/controllers/microphone_tuner_store.dart';
import '../devices/controllers/midi_input_controller.dart';
import '../devices/controllers/midi_input_store.dart';
import '../local_files/controllers/local_files_controller.dart';
import '../local_files/controllers/local_files_store.dart';
import '../metronome/controllers/metronome_controller.dart';
import '../metronome/controllers/metronome_store.dart';
import '../midi_shortcuts/controllers/midi_shortcuts_controller.dart';
import '../midi_shortcuts/controllers/midi_shortcuts_store.dart';
import '../sound/controllers/sound_chord_preview_controller.dart';
import '../sound/controllers/sound_controller.dart';
import '../sound/controllers/sound_store.dart';
import '../play_along/controllers/play_along_controller.dart';
import '../play_along/controllers/play_along_cursor_store.dart';
import '../play_along/controllers/play_along_recent_store.dart';
import '../play_along/controllers/play_along_store.dart';
import '../play_along/controllers/play_along_session_store.dart';
import '../play_along/controllers/play_along_trace_store.dart';
import '../play_along/controllers/play_along_view_store.dart';
import '../practice/controllers/practice_controller.dart';
import '../levels/controllers/levels_controller.dart';
import '../levels/controllers/levels_store.dart';
import '../scoring/controllers/scoring_controller.dart';
import '../scoring/controllers/scoring_store.dart';
import '../instrument_view/piano/controllers/piano_store.dart';
import '../instrument_view/violin/controllers/violin_store.dart';
import '../play_along/controllers/play_along_fingering_controller.dart';
import '../play_along/controllers/play_along_playback_controller.dart';
import '../play_along/controllers/play_along_run_controller.dart';
import '../play_along/controllers/play_along_scoring_controller.dart';
import '../play_along/controllers/play_along_session_controller.dart';
import '../play_along/controllers/play_along_trace_controller.dart';
import '../play_along/controllers/play_along_view_controller.dart';
import '../settings/controllers/settings_controller.dart';
import '../settings/controllers/settings_store.dart';
import '../sound/controllers/sound_choice_controller.dart';
import '../sound_presets/controllers/sound_presets_controller.dart';
import '../sound_presets/controllers/sound_presets_store.dart';
import 'controllers/held_notes_store.dart';
import 'controllers/keys_held_store.dart';
import 'controllers/note_trail_store.dart';
import 'controllers/shell_controller.dart';
import 'controllers/shell_free_play_controller.dart';
import 'controllers/shell_hot_keys_controller.dart';
import 'controllers/shell_layout_controller.dart';
import 'controllers/shell_open_with_controller.dart';
import 'controllers/shell_tray_controller.dart';
import 'controllers/shell_performance_controller.dart';
import 'controllers/shell_song_controller.dart';
import 'controllers/shell_store.dart';
import 'pages/shell_page.dart';

class ShellRouteConfig extends AppRouteConfig {
  static const basePath = 'shell';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return ShellRoute();
  }
}

class ShellRoute extends AppRoute {
  ShellRoute();

  late final store = ShellStore()..playbackPanelOpen = !_isTouchPlatform;
  late final settingsStore = AppDependencies.get<SettingsStore>();
  late final accountStore = AccountStore();
  late final localFilesStore = LocalFilesStore();
  late final aboutStore = AboutStore();
  late final heldNotesStore = HeldNotesStore();
  late final keysHeldStore = KeysHeldStore();
  late final noteTrailStore = NoteTrailStore();
  late final noteEffectsStore = NoteEffectsStore();
  bool get _isTouchPlatform => switch (defaultTargetPlatform) {
    TargetPlatform.android || TargetPlatform.iOS => true,
    _ => false,
  };

  late final pianoStore = PianoStore(touchSized: _isTouchPlatform);
  late final pianoController = PianoController(store: pianoStore);
  late final violinStore = ViolinStore();
  late final soundStore = AppDependencies.get<SoundStore>();
  late final midiShortcutsStore = MidiShortcutsStore();
  late final soundPresetsStore = AppDependencies.get<SoundPresetsStore>();
  late final levelsStore = LevelsStore();
  late final scoringStore = ScoringStore();
  late final midiInputStore = MidiInputStore();
  late final microphoneInputStore = MicrophoneInputStore();
  late final microphoneTunerStore = MicrophoneTunerStore();
  late final audioOutputStore = AudioOutputStore();
  late final metronomeStore = MetronomeStore();
  late final playAlongStore = PlayAlongStore();
  late final playAlongCursorStore = PlayAlongCursorStore();
  late final playAlongTraceStore = PlayAlongTraceStore();
  late final playAlongSessionStore = PlayAlongSessionStore();
  late final playAlongViewStore = PlayAlongViewStore();
  late final playAlongRecentStore = PlayAlongRecentStore();
  late final scoreViewStore = ScoreViewStore();
  late final scorePlaybackStore = ScorePlaybackStore();
  late final blankSheetStore = BlankSheetStore();
  late final blankSheetCursorStore = BlankSheetCursorStore();
  late final blankSheetController = BlankSheetController(
    AppDependencies.get(),
    AppDependencies.get(),
    store: blankSheetStore,
    cursor: blankSheetCursorStore,
    scoreView: ScoreViewController(
      store: ScoreViewStore(),
      playback: ScorePlaybackStore(),
    ),
  );

  late final soundController = SoundController(
    AppDependencies.get(),
    AppDependencies.get(),
    store: soundStore,
    soundPresetsController: SoundPresetsController(
      AppDependencies.get(),
      store: soundPresetsStore,
    ),
    soundChoiceController: SoundChoiceController(
      AppDependencies.get(),
      AppDependencies.get(),
      store: soundStore,
    ),
    chordPreviewController: SoundChordPreviewController(AppDependencies.get()),
  );

  late final playAlongViewController = PlayAlongViewController(
    store: playAlongStore,
    viewStore: playAlongViewStore,
    scoreView: ScoreViewController(
      store: scoreViewStore,
      playback: scorePlaybackStore,
    ),
  );

  late final playAlongTraceController = PlayAlongTraceController(
    AppDependencies.get(),
    store: playAlongStore,
    cursor: playAlongCursorStore,
    viewStore: playAlongViewStore,
    traces: playAlongTraceStore,
    session: playAlongSessionStore,
    viewController: playAlongViewController,
  );

  late final playAlongScoringController = PlayAlongScoringController(
    AppDependencies.get(),
    store: playAlongStore,
    cursor: playAlongCursorStore,
    viewStore: playAlongViewStore,
    session: playAlongSessionStore,
    precision: const PrecisionEntity(),
  );

  late final playAlongRunController = PlayAlongRunController(
    AppDependencies.get(),
    store: playAlongStore,
    cursor: playAlongCursorStore,
    viewStore: playAlongViewStore,
    viewController: playAlongViewController,
    traceController: playAlongTraceController,
    scoringController: playAlongScoringController,
  );

  late final playAlongController = PlayAlongController(
    AppDependencies.get(),
    AppDependencies.get(),
    AppDependencies.get(),
    AppDependencies.get(),
    AppDependencies.get(),
    AppDependencies.get(),
    store: playAlongStore,
    cursor: playAlongCursorStore,
    viewStore: playAlongViewStore,
    recentStore: playAlongRecentStore,
    session: playAlongSessionStore,
    viewController: playAlongViewController,
    traceController: playAlongTraceController,
    scoringController: playAlongScoringController,
    runController: playAlongRunController,
    playbackController: PlayAlongPlaybackController(
      AppDependencies.get(),
      store: playAlongStore,
      cursor: playAlongCursorStore,
      viewStore: playAlongViewStore,
      session: playAlongSessionStore,
      scoringController: playAlongScoringController,
      runController: playAlongRunController,
    ),
    sessionController: PlayAlongSessionController(
      AppDependencies.get(),
      store: playAlongStore,
      viewStore: playAlongViewStore,
      session: playAlongSessionStore,
      traceController: playAlongTraceController,
    ),
    fingeringController: PlayAlongFingeringController(
      AppDependencies.get(),
      store: playAlongStore,
      cursor: playAlongCursorStore,
      viewStore: playAlongViewStore,
      viewController: playAlongViewController,
      runController: playAlongRunController,
    ),
  );

  late final midiInputController = MidiInputController(
    AppDependencies.get(),
    store: midiInputStore,
  );

  late final microphoneInputController = MicrophoneInputController(
    AppDependencies.get(),
    store: microphoneInputStore,
    tunerStore: microphoneTunerStore,
  );

  late final audioOutputController = AudioOutputController(
    AppDependencies.get(),
    store: audioOutputStore,
  );

  late final metronomeController = MetronomeController(
    AppDependencies.get(),
    store: metronomeStore,
  );

  late final midiShortcutsController = MidiShortcutsController(
    AppDependencies.get(),
    store: midiShortcutsStore,
  );

  late final practiceController = PracticeController(
    soundController: soundController,
    playAlongController: playAlongController,
  );

  late final accountController = AccountController(
    AppDependencies.get(),
    store: accountStore,
  );

  late final levelsController = LevelsController(
    AppDependencies.get(),
    store: levelsStore,
  );

  late final scoringController = ScoringController(
    AppDependencies.get(),
    store: scoringStore,
  );

  late final settingsController = SettingsController(
    AppDependencies.get(),
    store: settingsStore,
  );

  late final noteEffectsController = NoteEffectsController(
    FragmentProgram.fromAsset,
    store: noteEffectsStore,
  );

  late final recommendedSoundFontsController = RecommendedSoundFontsController(
    AppDependencies.get(),
    AppDependencies.get(),
    store: RecommendedSoundFontsStore(),
  );

  late final localFilesController = LocalFilesController(
    AppDependencies.get(),
    AppDependencies.get(),
    store: localFilesStore,
  );

  late final aboutController = AboutController(
    AppDependencies.get(),
    store: aboutStore,
  );

  late final layoutController = ShellLayoutController(
    AppDependencies.get(),
    store: store,
    settingsController: settingsController,
  );

  late final performanceController = ShellPerformanceController(
    heldNotesStore: heldNotesStore,
    keysHeldStore: keysHeldStore,
    noteTrailStore: noteTrailStore,
    soundController: soundController,
    playAlongController: playAlongController,
    blankSheetController: blankSheetController,
    noteEffectsController: noteEffectsController,
    microphoneInputController: microphoneInputController,
  );

  late final freePlayController = ShellFreePlayController(
    store: store,
    keysHeldStore: keysHeldStore,
    layoutController: layoutController,
    performanceController: performanceController,
    blankSheetController: blankSheetController,
    metronomeController: metronomeController,
    playAlongController: playAlongController,
  );

  late final songController = ShellSongController(
    store: store,
    keysHeldStore: keysHeldStore,
    performanceController: performanceController,
    playAlongController: playAlongController,
    practiceController: practiceController,
    soundController: soundController,
    metronomeController: metronomeController,
    scoringController: scoringController,
    levelsController: levelsController,
    pianoController: pianoController,
  );

  late final soundFontController = ShellSoundFontController(
    soundController: soundController,
    previewController: SoundFontPreviewController(
      AppDependencies.get(),
      AppDependencies.get(),
      store: SoundFontPreviewStore(),
    ),
    hotKeysController: hotKeysController,
  );

  late final trayController = ShellTrayController(AppDependencies.get());

  late final openWithController = ShellOpenWithController(
    AppDependencies.get(),
    store: store,
    songController: songController,
    soundFontController: soundFontController,
  );

  late final hotKeysController = ShellHotKeysController(
    midiShortcutsController: midiShortcutsController,
    soundController: soundController,
    settingsController: settingsController,
    metronomeController: metronomeController,
    playAlongController: playAlongController,
    songController: songController,
  );

  @override
  String toPath() => Uri(
    path: '/${ShellRouteConfig.basePath}',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return ShellPage(
      controller: ShellController(
        store: store,
        heldNotesStore: heldNotesStore,
        keysHeldStore: keysHeldStore,
        noteTrailStore: noteTrailStore,
        pianoStore: pianoStore,
        violinStore: violinStore,
        soundController: soundController,
        midiInputController: midiInputController,
        microphoneInputController: microphoneInputController,
        audioOutputController: audioOutputController,
        metronomeController: metronomeController,
        midiShortcutsController: midiShortcutsController,
        playAlongController: playAlongController,
        practiceController: practiceController,
        accountController: accountController,
        levelsController: levelsController,
        scoringController: scoringController,
        settingsController: settingsController,
        blankSheetController: blankSheetController,
        noteEffectsController: noteEffectsController,
        localFilesController: localFilesController,
        recommendedSoundFontsController: recommendedSoundFontsController,
        aboutController: aboutController,
        previewPlayer: AppDependencies.get(),
        layoutController: layoutController,
        performanceController: performanceController,
        freePlayController: freePlayController,
        songController: songController,
        hotKeysController: hotKeysController,
        openWithController: openWithController,
        trayController: trayController,
        soundFontController: soundFontController,
      ),
    );
  }
}
