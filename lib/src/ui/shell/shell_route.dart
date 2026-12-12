import 'dart:ui' show FragmentProgram;

import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';
import 'package:sheet_music/sheet_music.dart';

import '../about/controllers/about_controller.dart';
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
import '../settings/controllers/settings_controller.dart';
import '../settings/controllers/settings_store.dart';
import '../sound_presets/controllers/sound_presets_controller.dart';
import '../sound_presets/controllers/sound_presets_store.dart';
import 'controllers/held_notes_store.dart';
import 'controllers/keys_held_store.dart';
import 'controllers/note_trail_store.dart';
import 'controllers/shell_controller.dart';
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

  late final store = ShellStore();
  late final settingsStore = AppDependencies.get<SettingsStore>();
  late final accountStore = AccountStore();
  late final localFilesStore = LocalFilesStore();
  late final aboutStore = AboutStore();
  late final heldNotesStore = HeldNotesStore();
  late final keysHeldStore = KeysHeldStore();
  late final noteTrailStore = NoteTrailStore();
  late final noteEffectsStore = NoteEffectsStore();
  late final pianoStore = PianoStore();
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
    AppDependencies.get(),
    store: soundStore,
    soundPresetsController: SoundPresetsController(
      AppDependencies.get(),
      store: soundPresetsStore,
    ),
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
    traces: playAlongTraceStore,
    session: playAlongSessionStore,
    scoreView: ScoreViewController(
      store: scoreViewStore,
      playback: scorePlaybackStore,
    ),
  );

  @override
  String toPath() => Uri(
    path: '/${ShellRouteConfig.basePath}',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return ShellPage(
      controller: ShellController(
        AppDependencies.get(),
        store: store,
        heldNotesStore: heldNotesStore,
        keysHeldStore: keysHeldStore,
        noteTrailStore: noteTrailStore,
        pianoStore: pianoStore,
        violinStore: violinStore,
        soundController: soundController,
        midiInputController: MidiInputController(
          AppDependencies.get(),
          store: midiInputStore,
        ),
        microphoneInputController: MicrophoneInputController(
          AppDependencies.get(),
          store: microphoneInputStore,
          tunerStore: microphoneTunerStore,
        ),
        audioOutputController: AudioOutputController(
          AppDependencies.get(),
          store: audioOutputStore,
        ),
        metronomeController: MetronomeController(
          AppDependencies.get(),
          store: metronomeStore,
        ),
        midiShortcutsController: MidiShortcutsController(
          AppDependencies.get(),
          store: midiShortcutsStore,
        ),
        playAlongController: playAlongController,
        practiceController: PracticeController(
          soundController: soundController,
          playAlongController: playAlongController,
        ),
        accountController: AccountController(
          AppDependencies.get(),
          store: accountStore,
        ),
        levelsController: LevelsController(
          AppDependencies.get(),
          store: levelsStore,
        ),
        scoringController: ScoringController(
          AppDependencies.get(),
          store: scoringStore,
        ),
        settingsController: SettingsController(
          AppDependencies.get(),
          store: settingsStore,
        ),
        blankSheetController: blankSheetController,
        noteEffectsController: NoteEffectsController(
          FragmentProgram.fromAsset,
          store: noteEffectsStore,
        ),
        localFilesController: LocalFilesController(
          AppDependencies.get(),
          store: localFilesStore,
        ),
        aboutController: AboutController(
          AppDependencies.get(),
          store: aboutStore,
        ),
        previewPlayer: AppDependencies.get(),
      ),
    );
  }
}
