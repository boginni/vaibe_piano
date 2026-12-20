import 'package:vaibe_piano/src/ui/instrument_view/piano/controllers/piano_controller.dart';
import 'package:media_playback_components/media_playback_components.dart';
import 'package:vaibe_piano/src/ui/recommended_sound_fonts/controllers/recommended_sound_fonts_controller.dart';
import 'package:vaibe_piano/src/ui/recommended_sound_fonts/controllers/recommended_sound_fonts_store.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/shell_sound_font_controller.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/shell_tray_controller.dart';
import 'package:vaibe_piano/src/domain/repositories/tray_repository.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_font_preview_controller.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_font_preview_store.dart';
import 'package:vaibe_piano/src/domain/repositories/open_with_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/screen_view_repository.dart';
import 'package:vaibe_piano/src/ui/levels/controllers/levels_controller.dart';
import 'package:vaibe_piano/src/ui/scoring/controllers/scoring_controller.dart';
import 'package:vaibe_piano/src/ui/about/controllers/about_controller.dart';
import 'package:vaibe_piano/src/ui/midi_shortcuts/controllers/midi_shortcuts_controller.dart';
import 'package:vaibe_piano/src/ui/metronome/controllers/metronome_controller.dart';
import 'package:vaibe_piano/src/ui/local_files/controllers/local_files_controller.dart';
import 'package:vaibe_piano/src/ui/practice/controllers/practice_controller.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/audio_output_controller.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/microphone_input_controller.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/midi_input_controller.dart';
import 'package:vaibe_piano/src/ui/effects/controllers/note_effects_controller.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/note_trail_store.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/keys_held_store.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/shell_controller.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/shell_store.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/shell_performance_controller.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/shell_layout_controller.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/shell_song_controller.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/shell_free_play_controller.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/held_notes_store.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/shell_hot_keys_controller.dart';
import 'package:vaibe_piano/src/ui/shell/controllers/shell_open_with_controller.dart';

import '../fakes/fake_repositories.dart';

import 'package:vaibe_piano/src/ui/settings/controllers/settings_controller.dart';
import 'package:vaibe_piano/src/ui/blank_sheet/controllers/blank_sheet_controller.dart';
import 'package:vaibe_piano/src/ui/instrument_view/piano/controllers/piano_store.dart';
import 'package:vaibe_piano/src/ui/instrument_view/violin/controllers/violin_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_controller.dart';
import 'package:vaibe_piano/src/ui/account/controllers/account_controller.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_controller.dart';

/// The shell's controllers, wired as in the app, on the stores and the other
/// controllers of a test.
ShellController shellControllerFixture(
  ScreenViewRepository views, {
  required ShellStore store,
  required HeldNotesStore heldNotesStore,
  required KeysHeldStore keysHeldStore,
  required NoteTrailStore noteTrailStore,
  required PianoStore pianoStore,
  required ViolinStore violinStore,
  required SoundController soundController,
  required MidiInputController midiInputController,
  required MicrophoneInputController microphoneInputController,
  required AudioOutputController audioOutputController,
  required MetronomeController metronomeController,
  required PlayAlongController playAlongController,
  required MidiShortcutsController midiShortcutsController,
  required PracticeController practiceController,
  required SettingsController settingsController,
  required AccountController accountController,
  required LevelsController levelsController,
  required ScoringController scoringController,
  required BlankSheetController blankSheetController,
  required NoteEffectsController noteEffectsController,
  required LocalFilesController localFilesController,
  required AboutController aboutController,
  required MediaPlayerController previewPlayer,
  OpenWithRepository? openWith,
  TrayRepository? tray,
  SoundFontPreviewController? soundFontPreviewController,
  RecommendedSoundFontsController? recommendedSoundFontsController,
}) {
  final layoutController = ShellLayoutController(
    views,
    store: store,
    settingsController: settingsController,
  );

  final performanceController = ShellPerformanceController(
    heldNotesStore: heldNotesStore,
    keysHeldStore: keysHeldStore,
    noteTrailStore: noteTrailStore,
    soundController: soundController,
    playAlongController: playAlongController,
    blankSheetController: blankSheetController,
    noteEffectsController: noteEffectsController,
    microphoneInputController: microphoneInputController,
  );

  final freePlayController = ShellFreePlayController(
    store: store,
    keysHeldStore: keysHeldStore,
    layoutController: layoutController,
    performanceController: performanceController,
    blankSheetController: blankSheetController,
    metronomeController: metronomeController,
    playAlongController: playAlongController,
  );

  final songController = ShellSongController(
    store: store,
    keysHeldStore: keysHeldStore,
    performanceController: performanceController,
    playAlongController: playAlongController,
    practiceController: practiceController,
    soundController: soundController,
    metronomeController: metronomeController,
    scoringController: scoringController,
    levelsController: levelsController,
    pianoController: PianoController(store: pianoStore),
  );

  final hotKeysController = ShellHotKeysController(
    midiShortcutsController: midiShortcutsController,
    soundController: soundController,
    settingsController: settingsController,
    metronomeController: metronomeController,
    playAlongController: playAlongController,
    songController: songController,
  );

  final soundFontController = ShellSoundFontController(
    soundController: soundController,
    previewController:
        soundFontPreviewController ??
        SoundFontPreviewController(
          FakeSoundFontPreviewRepository(),
          FakeSynthRepository(),
          store: SoundFontPreviewStore(),
        ),
    hotKeysController: hotKeysController,
  );

  return ShellController(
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
    playAlongController: playAlongController,
    midiShortcutsController: midiShortcutsController,
    practiceController: practiceController,
    settingsController: settingsController,
    accountController: accountController,
    levelsController: levelsController,
    scoringController: scoringController,
    blankSheetController: blankSheetController,
    noteEffectsController: noteEffectsController,
    localFilesController: localFilesController,
    recommendedSoundFontsController:
        recommendedSoundFontsController ??
        RecommendedSoundFontsController(
          FakeRecommendedSoundFontsRepository(),
          FakeBrowserRepository(),
          store: RecommendedSoundFontsStore(),
        ),
    aboutController: aboutController,
    previewPlayer: previewPlayer,
    layoutController: layoutController,
    performanceController: performanceController,
    freePlayController: freePlayController,
    songController: songController,
    hotKeysController: hotKeysController,
    openWithController: ShellOpenWithController(
      openWith ?? FakeOpenWithRepository(),
      store: store,
      songController: songController,
      soundFontController: soundFontController,
    ),
    soundFontController: soundFontController,
    trayController: ShellTrayController(tray ?? FakeTrayRepository()),
  );
}
