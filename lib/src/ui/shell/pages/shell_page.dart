import 'package:custom_go_router/custom_go_router.dart';

import '../../account/components/account_failure_component.dart';
import '../../account/components/account_loading_component.dart';
import '../../account/components/account_ready_component.dart';
import '../../account/controllers/account_store.dart';
import '../../auth/routes/sign_in_route.dart';
import '../../auth/routes/sign_up_route.dart';

import 'dart:async';

import 'dart:ui' show AppExitResponse;

import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:media_playback_components/media_playback_components.dart';
import 'package:flutter/services.dart';

import '../../app/extensions/picker_texts_extensions.dart';
import '../../../domain/dto/entities/settings/note_naming_enum.dart';
import '../../../domain/dto/entities/sound/sound_control_enum.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../input/components/computer_keyboard_map.dart';
import '../../blank_sheet/components/blank_sheet_component.dart';
import '../../play_along/components/play_along_session_controls_component.dart';
import '../../play_along/components/play_along_recent_component.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../about/components/about_component.dart';
import '../../local_files/components/local_files_component.dart';
import '../../settings/components/settings_hot_keys_component.dart';
import '../../settings/components/settings_input_component.dart';
import '../../settings/components/settings_instruments_component.dart';
import '../../settings/components/settings_pitch_detection_component.dart';
import '../../settings/components/settings_reverb_component.dart';
import '../../settings/components/settings_sound_fonts_component.dart';
import '../../settings/controllers/settings_tab_enum.dart';
import '../../../domain/dto/entities/settings/settings_entity.dart';
import '../components/shell_instrument_view_component.dart';
import '../components/shell_note_effects_component.dart';
import '../../sound/components/sound_instrument_cards_component.dart';
import '../components/shell_layout_component.dart';
import '../components/shell_metronome_panel_component.dart';
import '../../practice/components/practice_panel_component.dart';
import '../components/shell_playback_panel_component.dart';
import '../components/shell_sheet_panel_component.dart';
import '../../settings/components/settings_dialog_component.dart';
import '../../settings/components/settings_failure_component.dart';
import '../../settings/components/settings_loading_component.dart';
import '../../settings/components/settings_metronome_component.dart';
import '../../settings/components/settings_output_component.dart';
import '../../settings/components/settings_success_component.dart';
import '../../settings/controllers/settings_store.dart';
import '../components/shell_song_bar_component.dart';
import '../../song_view/components/song_view_component.dart';
import '../../sound/components/sound_channel_controls_button_component.dart';
import '../../sound/components/sound_channel_controls_component.dart';
import '../../sound/components/sound_channel_menu_component.dart';
import '../../levels/components/levels_dialog_component.dart';
import '../../practice/components/practice_pick_component.dart';
import '../../practice/components/practice_song_component.dart';
import '../../scoring/components/scoring_result_component.dart';
import '../components/shell_status_bar_component.dart';
import '../components/shell_status_component.dart';
import '../components/shell_view_panel_component.dart';
import '../../practice/components/practice_your_parts_component.dart';
import '../controllers/shell_controller.dart';

class ShellPage extends StatefulWidget {
  const ShellPage({
    super.key,
    required this.controller,
  });

  final ShellController controller;

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  ShellController get controller => widget.controller;

  late final AppLifecycleListener lifecycle;

  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(
      onExitRequested: () async {
        await controller.keepBeforeExit();
        return AppExitResponse.exit;
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      init();
    });
  }

  Future<void> init() async {
    final l10n = context.l10n;
    await controller.init(
      letterNames: l10n.c_d_e_f_g_a_b.split(','),
      solfegeNames: l10n.do_re_mi_fa_sol_la_si.split(','),
    );
  }

  @override
  void dispose() {
    lifecycle.dispose();
    controller.dispose();
    super.dispose();
  }

  KeyEventResult onKey(FocusNode node, KeyEvent event) {
    if (event is KeyRepeatEvent) {
      return KeyEventResult.handled;
    }
    final down = event is KeyDownEvent;
    final key = event.physicalKey;

    if (HardwareKeyboard.instance.isControlPressed) {
      final zoom = switch (event.logicalKey) {
        LogicalKeyboardKey.equal ||
        LogicalKeyboardKey.numpadAdd => controller.playAlongController.zoomIn,
        LogicalKeyboardKey.minus || LogicalKeyboardKey.numpadSubtract =>
          controller.playAlongController.zoomOut,
        LogicalKeyboardKey.digit0 => controller.playAlongController.resetZoom,
        _ => null,
      };
      if (zoom != null) {
        if (down) {
          zoom();
        }
        return KeyEventResult.handled;
      }
    }

    final plays = controller.settingsController.settings.computerKeyboard;
    if (plays && key == ComputerKeyboardMap.pedal) {
      controller.setPedal(pressed: down);
      return KeyEventResult.handled;
    }
    if (key == ComputerKeyboardMap.metronome) {
      if (down) {
        controller.metronomeController.toggleRunning();
      }
      return KeyEventResult.handled;
    }
    final note = plays ? ComputerKeyboardMap.notes[key] : null;
    if (note == null) {
      return KeyEventResult.ignored;
    }
    down ? controller.pressKey(note) : controller.releaseKey(note);
    return KeyEventResult.handled;
  }

  Widget soundMenu(SynthChannelEntity channel) {
    final sound = controller.soundController;
    return SoundChannelMenuComponent(
      soundStore: sound.store,
      channel: channel,
      onSelect: (choice) => sound.selectSound(channel, choice),
      onChooseSoundFont: () =>
          sound.chooseSoundFont(label: context.l10n.soundfonts),
      onUseSoundFont: sound.useSoundFont,
    );
  }

  Widget soundControls(SynthChannelEntity channel, {bool enabled = true}) {
    final sound = controller.soundController;
    final presets = sound.soundPresetsController;
    return SoundChannelControlsComponent(
      soundStore: sound.store,
      presetsStore: presets.store,
      channel: channel,
      enabled: enabled,
      onControl: (control, value) => sound.setControl(channel, control, value),
      onPitchBend: (amount) => sound.setPitchBend(channel, amount),
      onPreview: ({required down}) => sound.preview(channel, down: down),
      onApplyPreset: (preset) {
        sound.applyPreset(channel, preset);
        unawaited(presets.used(preset));
      },
      onOverwritePreset: (preset) => sound.overwritePreset(channel, preset),
      onRestorePreset: presets.restore,
      onStartNaming: presets.startNaming,
      onSavePreset: () => sound.savePreset(channel),
      onDeletePreset: presets.delete,
    );
  }

  Widget soundControlsButton(SynthChannelEntity channel, String title) =>
      SoundChannelControlsButtonComponent(
        title: title,
        controls: soundControls(channel),
      );

  Future<void> openLevels() => showDialog<void>(
    context: context,
    builder: (dialogContext) => LevelsDialogComponent(
      store: controller.levelsController.store,
      current: switch (controller.playAlongController.store.state) {
        PlayAlongStoreReadyState(:final level) => level,
        _ => null,
      },
      onOpen: (level) {
        Navigator.of(dialogContext).pop();
        unawaited(controller.openLevel(level));
      },
    ),
  );

  // On a tab, or where it was left. The computer's keys play on while it is
  // open, to hear what is set.
  Future<void> openSettings([SettingsTabEnum? tab]) async {
    if (tab != null) {
      controller.showSettingsTab(tab);
    }
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Focus(
        autofocus: true,
        onKeyEvent: onKey,
        child: ListenableBuilder(
          listenable: Listenable.merge([
            controller.store,
            controller.settingsController.store,
          ]),
          builder: (context, child) => SettingsDialogComponent(
            tab: controller.store.settingsTab,
            onTab: controller.showSettingsTab,
            children: switch (controller.store.settingsTab) {
              SettingsTabEnum.account => [accountSettings(dialogContext)],
              SettingsTabEnum.general => [generalSettings()],
              SettingsTabEnum.metronome => [metronomeSettings()],
              SettingsTabEnum.hotKeys => [hotKeysSettings(context)],
              SettingsTabEnum.instruments => [instrumentsSettings(context)],
              SettingsTabEnum.input => inputSettings(context),
              SettingsTabEnum.sound => soundSettings(),
              SettingsTabEnum.localFiles => [localFilesSettings()],
              SettingsTabEnum.about => [aboutSettings(context)],
            },
          ),
        ),
      ),
    );
    controller.leaveSettingsTab();
  }

  List<String> noteNames(BuildContext context) =>
      switch (controller.settingsController.settings.naming) {
        NoteNamingEnum.letters => context.l10n.c_d_e_f_g_a_b.split(','),
        NoteNamingEnum.solfege => context.l10n.do_re_mi_fa_sol_la_si.split(','),
      };

  Widget accountSettings(BuildContext dialogContext) {
    final account = controller.accountController;
    return ValueListenableBuilder(
      valueListenable: account.store,
      builder: (context, state, child) => switch (state) {
        AccountStoreInitialState() => const SizedBox.shrink(),
        AccountStoreLoadingState() => const AccountLoadingComponent(),
        AccountStoreFailureState(:final failure) => AccountFailureComponent(
          failure: failure,
        ),
        AccountStoreReadyState(account: final signedIn) =>
          AccountReadyComponent(
            account: signedIn,
            onSignIn: () {
              Navigator.of(dialogContext).pop();
              unawaited(this.context.pushRoute(SignInRoute()));
            },
            onCreateAccount: () {
              Navigator.of(dialogContext).pop();
              unawaited(
                this.context.pushRoute(
                  SignUpRoute(isUpgradingGuest: signedIn.isGuest),
                ),
              );
            },
            onSignOut: account.signOut,
          ),
      },
    );
  }

  Widget generalSettings() => settingsState(
    (settings) => SettingsSuccessComponent(
      settings: settings,
      onThemeMode: controller.settingsController.setThemeMode,
      onLanguage: controller.settingsController.setLanguage,
      onNaming: controller.setNaming,
      onEffects: controller.setEffects,
      onOnePanel: controller.setOnePanel,
      onFastStart: controller.settingsController.setFastStart,
      onKeepOpen: controller.settingsController.setKeepOpen,
    ),
  );

  Widget settingsState(Widget Function(SettingsEntity settings) success) =>
      ValueListenableBuilder(
        valueListenable: controller.settingsController.store,
        builder: (context, state, child) => switch (state) {
          SettingsStoreInitialState() => const SizedBox.shrink(),
          SettingsStoreLoadingState() => const SettingsLoadingComponent(),
          SettingsStoreFailureState(:final failure) => SettingsFailureComponent(
            failure: failure,
          ),
          SettingsStoreSuccessState(:final settings) => success(settings),
        },
      );

  Widget metronomeSettings() {
    final metronome = controller.metronomeController;
    return ListenableBuilder(
      listenable: metronome.store,
      builder: (context, child) => SettingsMetronomeComponent(
        settings: metronome.store.heard,
        following: metronome.store.following,
        onBeatsPerBar: metronome.setBeatsPerBar,
        onTickSound: metronome.setTickSound,
        onRhythm: metronome.setRhythm,
        onAccent: metronome.setAccent,
        previewing: metronome.store.previewing,
        onPreviewSound: metronome.previewSound,
        onPreviewRhythm: metronome.previewRhythm,
      ),
    );
  }

  Widget hotKeysSettings(BuildContext context) {
    final shortcuts = controller.midiShortcutsController;
    final sound = controller.soundController;
    return SettingsHotKeysComponent(
      shortcutsStore: shortcuts.store,
      soundStore: sound.store,
      presetsStore: sound.soundPresetsController.store,
      noteNames: noteNames(context),
      onLearn: shortcuts.learn,
      onClear: shortcuts.clear,
      onAddSound: controller.addSoundShortcut,
      onChangeSound: shortcuts.changeSound,
      onRemoveSound: shortcuts.removeSound,
    );
  }

  Widget instrumentsSettings(BuildContext context) {
    final sound = controller.soundController;
    return SettingsInstrumentsComponent(
      soundStore: sound.store,
      microphoneStore: controller.microphoneInputController.store,
      songStore: controller.playAlongController.store,
      onMatch: controller.practiceController.setMatchInstrument,
      soundMenu: soundMenu(SynthChannelEntity.input),
      soundControls: ({required enabled}) =>
          soundControls(SynthChannelEntity.input, enabled: enabled),
    );
  }

  List<Widget> inputSettings(BuildContext context) {
    final midiInput = controller.midiInputController;
    final microphone = controller.microphoneInputController;
    return [
      settingsState(
        (settings) => SettingsInputComponent(
          computerKeyboard: settings.computerKeyboard,
          midiStore: midiInput.store,
          microphoneStore: microphone.store,
          onComputerKeyboard: controller.setComputerKeyboard,
          onConnect: midiInput.connect,
          onDisconnect: midiInput.disconnect,
          onPitchDetection: (on) => controller.setMicrophone(listening: on),
        ),
      ),
      const Divider(),
      SettingsPitchDetectionComponent(
        store: microphone.store,
        tunerStore: microphone.tunerStore,
        noteNames: noteNames(context),
        onOpenMicrophones: microphone.refresh,
        onSelectMicrophone: controller.selectMicrophone,
        onToggleFineTuning: microphone.togglePitchSettings,
        onSettings: microphone.setPitchSettings,
      ),
    ];
  }

  List<Widget> soundSettings() {
    final outputs = controller.audioOutputController.store;
    final sound = controller.soundController;
    return [
      SettingsSoundFontsComponent(
        store: sound.store,
        onUse: sound.useSoundFont,
        onChoose: () => sound.chooseSoundFont(label: context.l10n.soundfonts),
      ),
      const Divider(),
      ListenableBuilder(
        listenable: outputs,
        builder: (context, child) => SettingsOutputComponent(
          outputs: outputs.outputs,
          chosen: outputs.chosen,
          failure: outputs.failure,
          onOpen: outputs.listed
              ? controller.audioOutputController.refresh
              : null,
          onSelect: outputs.listed
              ? (target, output) =>
                    controller.selectOutput(output, target: target)
              : null,
        ),
      ),
      const Divider(),
      settingsState(
        (settings) => SettingsReverbComponent(
          added: settings.reverbAdded,
          onAdded: controller.setReverbAdded,
        ),
      ),
    ];
  }

  Widget localFilesSettings() => LocalFilesComponent(
    store: controller.localFilesController.store,
    onOpen: controller.localFilesController.open,
  );

  Widget aboutSettings(BuildContext context) => AboutComponent(
    store: controller.aboutController.store,
    onLicences: () => showLicensePage(
      context: context,
      applicationName: context.l10n.vaibe_piano,
      applicationVersion: controller.aboutController.store.info?.version,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shell = controller.store;
    final playAlong = controller.playAlongController;
    final sound = controller.soundController;
    final metronome = controller.metronomeController;
    final midiInput = controller.midiInputController;
    final microphone = controller.microphoneInputController;
    final blankSheet = controller.blankSheetController;
    return ValueListenableBuilder(
      valueListenable: controller.settingsController.store,
      builder: (context, state, child) {
        final noteNames = this.noteNames(context);
        final computerKeyboard =
            controller.settingsController.settings.computerKeyboard;
        return Scaffold(
          onDrawerChanged: (open) {
            if (!open) {
              controller.previewPlayer.stop();
            }
          },
          drawer: ValueListenableBuilder(
            valueListenable: playAlong.recentStore,
            builder: (context, recent, child) => PlayAlongRecentComponent(
              recent: recent,
              onOpenFile: () => controller.openSong(label: l10n.scores),
              onOpen: controller.openRecentSong,
              onForget: playAlong.forget,
              preview: (song) => MediaPreviewView(
                media: MediaEntity.ofPath(song.path),
                controller: controller.previewPlayer,
                texts: context.mediaPreviewTexts,
              ),
            ),
          ),
          body: Focus(
            autofocus: true,
            onKeyEvent: onKey,
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ShellPlaybackPanelComponent(
                        shellStore: shell,
                        songStore: playAlong.store,
                        sheetStore: playAlong.viewStore,
                        onClose: controller.togglePlaybackPanel,
                        onSpeed: controller.setPlayAlongSpeed,
                        instruments: (instruments) =>
                            SoundInstrumentCardsComponent(
                              instruments: instruments,
                              soundStore: sound.store,
                              songStore: playAlong.store,
                              onMuted: (channel, muted) =>
                                  sound.setMuted(channel, muted: muted),
                              onVolume: (channel, volume) => sound.setControl(
                                channel,
                                SoundControlEnum.volume,
                                volume,
                              ),
                              soundMenu: soundMenu,
                              soundControls: soundControlsButton,
                            ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            ShellSongBarComponent(
                              songStore: playAlong.store,
                              shellStore: shell,
                              metronomeStore: metronome.store,
                              onOpenSong: () =>
                                  controller.openSong(label: l10n.scores),
                              onOpenLevels: openLevels,
                              onTogglePlaybackPanel:
                                  controller.togglePlaybackPanel,
                              onListen: controller.toggleListening,
                              onLoopStart: playAlong.setLoopStart,
                              onLoopEnd: playAlong.setLoopEnd,
                              onClearLoop: playAlong.clearLoop,
                              onExport: playAlong.exportLoop,
                              onStartOver: controller.startOver,
                              onCloseSong: controller.closeSong,
                              onToggleViewPanel: controller.toggleViewPanel,
                              onToggleSheetPanel: controller.toggleSheetPanel,
                              onToggleMetronome: controller.toggleMetronome,
                              onOpenSettings: openSettings,
                              onTogglePracticePanel:
                                  controller.togglePracticePanel,
                            ),
                            ShellViewPanelComponent(
                              shellStore: shell,
                              songStore: playAlong.store,
                              onSongView: controller.setSongView,
                              onInstrumentView: controller.setInstrumentView,
                              onLayout: controller.setLayout,
                              onFreePlayView: controller.setFreePlayView,
                              onBlankSheetNotes: controller.setBlankSheetNotes,
                              onBlankSheetDots: controller.setBlankSheetDots,
                              onLaneLabel: controller.setLaneLabel,
                            ),
                            ShellSheetPanelComponent(
                              shellStore: shell,
                              songStore: playAlong.store,
                              sheetStore: playAlong.viewStore,
                              onSheetWidth: controller.setSheetWidth,
                              onShowHands: playAlong.showHands,
                              onNoteNames: playAlong.setNoteNames,
                              onHorizontal: playAlong.setHorizontal,
                              onFollow: playAlong.setFollow,
                              onTrace: playAlong.setTrace,
                              onZoomIn: playAlong.zoomIn,
                              onZoomOut: playAlong.zoomOut,
                              onResetZoom: playAlong.resetZoom,
                              onFingering: playAlong.setFingering,
                              onFingeringExplanation:
                                  playAlong.setFingeringExplanation,
                              onAskFingering: playAlong.askFingering,
                              onPasteFingering: playAlong.pasteFingering,
                              onRetryFingering: playAlong.copyFingeringRetry,
                              onClearFingering: playAlong.clearFingering,
                            ),
                            ShellMetronomePanelComponent(
                              shellStore: shell,
                              metronomeStore: metronome.store,
                              onRunningToggled: metronome.toggleRunning,
                              onBpmChanged: metronome.setBpm,
                              onVolumeChanged: metronome.setVolume,
                              onSync: metronome.setSync,
                              onCountIn: metronome.setCountIn,
                              onOpenSettings: () =>
                                  openSettings(SettingsTabEnum.metronome),
                            ),
                            ScoringResultComponent(
                              songStore: playAlong.store,
                              store: controller.scoringController.store,
                              onSave: controller.saveResult,
                              onAgain: controller.startOver,
                              onDismiss: playAlong.dismissResult,
                            ),
                            Expanded(
                              child: ListenableBuilder(
                                listenable: shell,
                                builder: (context, child) =>
                                    ShellLayoutComponent(
                                      layout: shell.view.layout,
                                      sideways:
                                          shell.view.instrumentView.strings !=
                                          null,
                                      song: SongViewComponent(
                                        noteNames: noteNames,
                                        songStore: playAlong.store,
                                        view: shell.view,
                                        status: ShellStatusComponent(
                                          noteNames: noteNames,
                                          computerKeyboard: computerKeyboard,
                                          soundStore: sound.store,
                                          heldNotesStore:
                                              controller.heldNotesStore,
                                          midiInputStore: midiInput.store,
                                          microphoneInputStore:
                                              microphone.store,
                                          shellStore: shell,
                                        ),
                                        trail: controller.noteTrailStore,
                                        cursor: playAlong.cursor,
                                        microphoneStore: microphone.store,
                                        tunerStore: microphone.tunerStore,
                                        scoreView: playAlong.scoreView,
                                        traces: playAlong.traces.sheet,
                                        onSeek: playAlong.seek,
                                        onAdvance: controller.advancePlayAlong,
                                        onCloseSong: controller.closeSong,
                                        songControls:
                                            PlayAlongSessionControlsComponent(
                                              store: playAlong.session,
                                              onPause: controller
                                                  .togglePlayAlongPause,
                                              onExport: playAlong.exportSession,
                                              onOpenExports:
                                                  playAlong.openExports,
                                              onClear: playAlong.clearPlayed,
                                            ),
                                        blankSheet: BlankSheetComponent(
                                          store: blankSheet.store,
                                          cursor: blankSheet.cursor,
                                          scoreView: blankSheet.scoreView,
                                          status: ShellStatusComponent(
                                            noteNames: noteNames,
                                            computerKeyboard: computerKeyboard,
                                            soundStore: sound.store,
                                            heldNotesStore:
                                                controller.heldNotesStore,
                                            midiInputStore: midiInput.store,
                                            microphoneInputStore:
                                                microphone.store,
                                            shellStore: shell,
                                          ),
                                          onAdvance:
                                              controller.advanceBlankSheet,
                                          onClear: controller.clearBlankSheet,
                                          onExport: blankSheet.export,
                                          onPause: blankSheet.togglePause,
                                          onOpenExports: blankSheet.openExports,
                                          maxWidth:
                                              shell.view.sheetWidth.maxWidth,
                                        ),
                                      ),
                                      status: ShellStatusComponent(
                                        noteNames: noteNames,
                                        computerKeyboard: computerKeyboard,
                                        soundStore: sound.store,
                                        heldNotesStore:
                                            controller.heldNotesStore,
                                        midiInputStore: midiInput.store,
                                        microphoneInputStore: microphone.store,
                                        shellStore: shell,
                                      ),
                                      instrument: ShellNoteEffectsComponent(
                                        store: controller
                                            .noteEffectsController
                                            .store,
                                        songStore: playAlong.store,
                                        violinStore: controller.violinStore,
                                        view: shell.view.instrumentView,
                                        child: ShellInstrumentViewComponent(
                                          noteNames: noteNames,
                                          view: shell.view.instrumentView,
                                          pianoStore: controller.pianoStore,
                                          violinStore: controller.violinStore,
                                          heldNotesStore:
                                              controller.heldNotesStore,
                                          songStore: playAlong.store,
                                          sheetStore: playAlong.viewStore,
                                          onNoteDown: controller.pressKey,
                                          onNoteUp: controller.releaseKey,
                                        ),
                                      ),
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ListenableBuilder(
                        listenable: shell,
                        builder: (context, child) => PracticePanelComponent(
                          open: shell.practicePanelOpen,
                          onClose: controller.togglePracticePanel,
                          song: PracticeSongComponent(
                            songStore: playAlong.store,
                            sheetStore: playAlong.viewStore,
                            scoringStore: controller.scoringController.store,
                            parts: PracticeYourPartsComponent(
                              songStore: playAlong.store,
                              sheetStore: playAlong.viewStore,
                              soundStore: sound.store,
                              onTogglePart:
                                  controller.practiceController.togglePart,
                              onHands: playAlong.setHands,
                            ),
                            pick: PracticePickComponent(
                              songStore: playAlong.store,
                              onOpenSong: () =>
                                  controller.openSong(label: l10n.scores),
                              onOpenLevels: openLevels,
                            ),
                            onAccompaniment: playAlong.setAccompaniment,
                            onRestartOnMistakes: playAlong.setRestartOnMistakes,
                            onMode: playAlong.setPracticeMode,
                            onDeleteAttempt: controller.deleteAttempt,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                ShellStatusBarComponent(
                  noteNames: noteNames,
                  midiInputStore: midiInput.store,
                  heldNotesStore: controller.heldNotesStore,
                  microphoneInputStore: microphone.store,
                  soundStore: sound.store,
                  audioOutputStore: controller.audioOutputController.store,
                  songStore: playAlong.store,
                  sheetStore: playAlong.viewStore,
                  onConnect: midiInput.connect,
                  onDisconnect: midiInput.disconnect,
                  onOpenSound: () => openSettings(SettingsTabEnum.instruments),
                  onOpenSettings: () => openSettings(SettingsTabEnum.sound),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
