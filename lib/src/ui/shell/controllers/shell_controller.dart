import '../../../domain/dto/entities/settings/note_effect_pace_enum.dart';
import '../../../domain/dto/entities/settings/note_effect_style_enum.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';

import 'dart:async';

import 'package:media_playback_components/media_playback_components.dart';

import '../../../domain/dto/entities/app/tray_menu_entity.dart';
import '../../../domain/dto/entities/shell/opened_file_kind_enum.dart';
import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/settings/note_naming_enum.dart';
import '../../devices/controllers/audio_output_controller.dart';
import '../../../domain/dto/entities/devices/audio_output_entity.dart';
import '../../../domain/dto/entities/devices/audio_output_target_enum.dart';
import '../../../domain/dto/entities/devices/microphone_entity.dart';
import '../../devices/controllers/microphone_input_controller.dart';
import '../../devices/controllers/midi_input_controller.dart';
import '../../metronome/controllers/metronome_controller.dart';
import '../../midi_shortcuts/controllers/midi_shortcuts_controller.dart';
import '../../sound/controllers/sound_controller.dart';
import '../../sound/controllers/sound_store.dart';
import '../../play_along/controllers/play_along_controller.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../practice/controllers/practice_controller.dart';
import '../../levels/controllers/levels_controller.dart';
import '../../scoring/controllers/scoring_controller.dart';
import '../../about/controllers/about_controller.dart';
import '../../account/controllers/account_controller.dart';
import '../../local_files/controllers/local_files_controller.dart';
import '../../effects/controllers/note_effects_controller.dart';
import '../../settings/controllers/settings_controller.dart';
import '../../settings/controllers/settings_tab_enum.dart';
import '../../instrument_view/piano/controllers/piano_store.dart';
import '../../instrument_view/violin/controllers/violin_store.dart';
import '../../blank_sheet/controllers/blank_sheet_controller.dart';
import 'held_notes_store.dart';
import 'keys_held_store.dart';
import 'note_trail_store.dart';
import 'shell_free_play_controller.dart';
import 'shell_hot_keys_controller.dart';
import 'shell_layout_controller.dart';
import 'shell_open_with_controller.dart';
import 'shell_tray_controller.dart';
import 'shell_sound_font_controller.dart';
import '../../recommended_sound_fonts/controllers/recommended_sound_fonts_controller.dart';
import 'shell_performance_controller.dart';
import 'shell_song_controller.dart';
import 'shell_store.dart';

class ShellController {
  const ShellController({
    required this.store,
    required this.heldNotesStore,
    required this.keysHeldStore,
    required this.noteTrailStore,
    required this.pianoStore,
    required this.violinStore,
    required this.soundController,
    required this.midiInputController,
    required this.microphoneInputController,
    required this.audioOutputController,
    required this.metronomeController,
    required this.playAlongController,
    required this.midiShortcutsController,
    required this.practiceController,
    required this.settingsController,
    required this.accountController,
    required this.levelsController,
    required this.scoringController,
    required this.blankSheetController,
    required this.noteEffectsController,
    required this.localFilesController,
    required this.recommendedSoundFontsController,
    required this.aboutController,
    required this.previewPlayer,
    required this.layoutController,
    required this.performanceController,
    required this.freePlayController,
    required this.songController,
    required this.hotKeysController,
    required this.openWithController,
    required this.soundFontController,
    required this.trayController,
    this.pointerVelocity = 0.75,
  });

  final ShellStore store;
  final HeldNotesStore heldNotesStore;
  final KeysHeldStore keysHeldStore;
  final NoteTrailStore noteTrailStore;
  final PianoStore pianoStore;
  final ViolinStore violinStore;
  final SoundController soundController;
  final MidiInputController midiInputController;
  final MicrophoneInputController microphoneInputController;
  final AudioOutputController audioOutputController;
  final MetronomeController metronomeController;
  final PlayAlongController playAlongController;
  final MidiShortcutsController midiShortcutsController;
  final PracticeController practiceController;
  final SettingsController settingsController;
  final AccountController accountController;
  final LevelsController levelsController;
  final ScoringController scoringController;
  final BlankSheetController blankSheetController;
  final NoteEffectsController noteEffectsController;
  final LocalFilesController localFilesController;
  final RecommendedSoundFontsController recommendedSoundFontsController;
  final AboutController aboutController;
  final MediaPlayerController previewPlayer;
  final ShellLayoutController layoutController;
  final ShellPerformanceController performanceController;
  final ShellFreePlayController freePlayController;
  final ShellSongController songController;
  final ShellHotKeysController hotKeysController;
  final ShellOpenWithController openWithController;
  final ShellSoundFontController soundFontController;
  final ShellTrayController trayController;

  /// The velocity of [play]'s notes from the mouse and computer keyboard.
  final double pointerVelocity;

  Future<void> init({
    required List<String> letterNames,
    required List<String> solfegeNames,
    required TrayMenuEntity trayMenu,
  }) async {
    noteTrailStore.clock.start();

    final launchResult = await openWithController.launchFile();
    final launchFile = launchResult.isFailure ? null : launchResult.success;
    final launchSong = launchFile?.kind == OpenedFileKindEnum.song
        ? launchFile
        : null;

    unawaited(accountController.init());

    unawaited(levelsController.init());

    unawaited(noteEffectsController.init());

    unawaited(localFilesController.init());

    unawaited(aboutController.init());

    unawaited(openWithController.registerWithSystem());
    await Future.wait([
      _initSound(),
      _connectInput(),
      microphoneInputController.restore(),
      playAlongController.init(
        letterNames: letterNames,
        solfegeNames: solfegeNames,
        shouldReopenLast: launchSong == null,
      ),
      layoutController.load(),
      _initSettings(),
      metronomeController.init(),
    ]);

    songController.tellMetronome();

    if (launchSong == null) {
      await songController.followSongOpen(shouldKeepSound: true);
    } else {
      await openWithController.open(launchSong);
    }

    if (launchFile != null && launchSong == null) {
      unawaited(openWithController.open(launchFile));
    }

    unawaited(openWithController.watch());

    if (settingsController.settings.keepOpen) {
      unawaited(trayController.follow(shouldKeepOpen: true, menu: trayMenu));
    }

    unawaited(hotKeysController.preloadSounds());
    freePlayController.open();

    if (settingsController.settings.microphone) {
      await _setListening(true);
    }

    if (launchResult.isFailure) {
      launchResult.failure.throwError();
    }
  }

  Future<void> _initSettings() async {
    await settingsController.init();
    playAlongController.viewController.setNaming(
      settingsController.settings.naming,
    );
    soundController.setReverbAdded(settingsController.settings.reverbAdded);
    noteEffectsController
      ..setEnabled(settingsController.settings.effects)
      ..setStyle(settingsController.settings.effectStyle)
      ..setPace(settingsController.settings.effectPace);
  }

  Future<void> setKeepOpen(
    bool isOn, {
    required TrayMenuEntity trayMenu,
  }) async {
    await settingsController.setKeepOpen(isOn);
    await trayController.follow(shouldKeepOpen: isOn, menu: trayMenu);
  }

  Future<void> setEffects(bool isOn) async {
    noteEffectsController.setEnabled(isOn);
    await settingsController.setEffects(isOn);
  }

  Future<void> setEffectStyle(NoteEffectStyleEnum style) async {
    noteEffectsController.setStyle(style);
    await settingsController.setEffectStyle(style);
  }

  Future<void> setEffectPace(NoteEffectPaceEnum pace) async {
    noteEffectsController.setPace(pace);
    await settingsController.setEffectPace(pace);
  }

  Future<void> setReverbAdded(bool isAdded) async {
    soundController.setReverbAdded(isAdded);
    await settingsController.setReverbAdded(isAdded);
  }

  Future<void> setNaming(NoteNamingEnum naming) async {
    await settingsController.setNaming(naming);
    playAlongController.viewController.setNaming(naming);
  }

  Future<void> _initSound() async {
    try {
      if (soundController.store.state is SoundStoreInitialState) {
        await soundController.init();
        await soundController.openLastUsedSoundFont();
      }
    } finally {
      if (soundController.store.state is SoundStoreSuccessState) {
        await audioOutputController.refresh();
        await audioOutputController.restore();
      }
    }
  }

  Future<void> _connectInput() async {
    await midiInputController.watch(
      onEvent: _playMidi,
      onStopped: performanceController.releaseAll,
    );
    await midiShortcutsController.init();
  }

  void dispose() {
    unawaited(accountController.close());

    unawaited(metronomeController.close());

    unawaited(openWithController.stopWatching());

    unawaited(soundFontController.closePreview());

    unawaited(midiInputController.stopWatching());

    unawaited(microphoneInputController.stop());

    metronomeController.stop();
    playAlongController.runController.stop();
    performanceController.releaseAll();
  }

  void play(MidiEvent event, {bool shouldSound = true}) {
    performanceController.performAsPlayer(event, shouldSound: shouldSound);

    final isBlankSheetShown = freePlayController.isShown;

    _passToSong(event, isBlankSheetShown: isBlankSheetShown);

    switch (event) {
      case NoteOnEvent(:final note, :final velocity):
        noteEffectsController.noteOn(
          note,
          strength: velocity,
          isWrong: _isWrong(note),
          sound: soundController.store.characterOf(SynthChannelEntity.input),
        );
      case NoteOffEvent(:final note):
        noteEffectsController.noteOff(note);
      default:
    }
  }

  bool _isWrong(int note) => switch (playAlongController.store.state) {
    PlayAlongStoreSuccessState(:final wrongNotes) => wrongNotes.contains(note),
    _ => false,
  };

  void _passToSong(MidiEvent event, {required bool isBlankSheetShown}) {
    switch (event) {
      case NoteOnEvent(:final note) when isBlankSheetShown:
        freePlayController.keepTempo();
        blankSheetController.noteOn(note);
      case NoteOffEvent(:final note) when isBlankSheetShown:
        blankSheetController.noteOff(note);
      case NoteOnEvent(:final note):
        final beatsLeft = metronomeController.store.countingIn;

        if (beatsLeft != null) {
          if (store.playbackDue || beatsLeft > 1) {
            return;
          }

          metronomeController.stopCountIn();
        }

        unawaited(playAlongController.notePlayed(note));
      case NoteOffEvent(:final note):
        if (playAlongController.noteReleased(note)) {
          unawaited(songController.countInAgain());
        }

      case SustainPedalEvent(pressed: final isPressed):
        unawaited(
          playAlongController.scoringController.pedal(isPressed: isPressed),
        );
      default:
    }
  }

  void _playMidi(MidiEvent event) {
    final isHotKey = midiShortcutsController.handle(
      event,
      hotKeysController.run,
    );

    if (isHotKey == false) {
      _playKey(event);
    }
  }

  void _playKey(MidiEvent event) {
    switch (event) {
      case NoteOnEvent(:final note):
        keysHeldStore.notes.add(note);
      case NoteOffEvent(:final note):
        keysHeldStore.notes.remove(note);
      default:
    }

    play(event);

    if (event is NoteOnEvent || event is NoteOffEvent) {
      microphoneInputController.showKeys(keysHeldStore.notes);
    }
  }

  void _playMicrophone(MidiEvent event) {
    final isHotKey = midiShortcutsController.handle(
      event,
      hotKeysController.run,
    );

    if (isHotKey == false) {
      play(event, shouldSound: false);
    }
  }

  Future<void> setMicrophone({required bool isListening}) async {
    await _setListening(isListening);
    await settingsController.setMicrophone(isListening);
  }

  Future<void> _setListening(bool isListening) => isListening
      ? microphoneInputController.start(
          onEvent: _playMicrophone,
          onPitch: freePlayController.heard,
          primary: playAlongController.traceController.primary,
        )
      : microphoneInputController.stop();

  Future<void> selectMicrophone(MicrophoneEntity? microphone) =>
      microphoneInputController.select(
        microphone,
        onEvent: _playMicrophone,
        onPitch: freePlayController.heard,
        primary: playAlongController.traceController.primary,
      );

  void pressKey(int note) => _playKey(NoteOnEvent(note, pointerVelocity));

  void releaseKey(int note) => _playKey(NoteOffEvent(note));

  void setPedal({required bool isPressed}) =>
      play(SustainPedalEvent(pressed: isPressed));

  Future<void> keepBeforeExit() async {
    await playAlongController.keepPlace();
    await soundController.soundChoiceController.flush();
    await metronomeController.keepNow();
  }

  Future<void> setComputerKeyboard(bool isOn) async {
    if (isOn == false) {
      performanceController.releaseAll();
    }

    await settingsController.setComputerKeyboard(isOn);
  }

  void showSettingsTab(SettingsTabEnum tab) {
    leaveSettingsTab();
    store.settingsTab = tab;

    if (tab == SettingsTabEnum.sound) {
      unawaited(recommendedSoundFontsController.load());
    }
  }

  void leaveSettingsTab() {
    metronomeController.stopPreview();
    midiShortcutsController.stopLearning();
  }

  Future<void> selectOutput(
    AudioOutputEntity? output, {
    AudioOutputTargetEnum? target,
  }) async {
    performanceController.releaseAll();
    await audioOutputController.select(output, target: target);
  }
}
