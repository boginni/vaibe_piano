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
import '../../practice/components/practice_input_section_component.dart';
import '../components/shell_instrument_view_component.dart';
import '../../sound/components/sound_instrument_cards_component.dart';
import '../components/shell_layout_component.dart';
import '../components/shell_metronome_panel_component.dart';
import '../../practice/components/practice_panel_component.dart';
import '../components/shell_playback_panel_component.dart';
import '../components/shell_sheet_panel_component.dart';
import '../../settings/components/settings_dialog_component.dart';
import '../../settings/components/settings_failure_component.dart';
import '../../settings/components/settings_loading_component.dart';
import '../../settings/components/settings_output_component.dart';
import '../../settings/components/settings_success_component.dart';
import '../../settings/controllers/settings_store.dart';
import '../components/shell_song_bar_component.dart';
import '../../song_view/components/song_view_component.dart';
import '../../sound/components/sound_channel_controls_button_component.dart';
import '../../sound/components/sound_channel_menu_component.dart';
import '../../levels/components/levels_dialog_component.dart';
import '../../practice/components/practice_no_song_component.dart';
import '../../practice/components/practice_song_component.dart';
import '../../practice/components/practice_sound_section_component.dart';
import '../../scoring/components/scoring_result_component.dart';
import '../../sound/components/sound_preset_base_component.dart';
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

    if (key == ComputerKeyboardMap.pedal) {
      controller.setPedal(pressed: down);
      return KeyEventResult.handled;
    }
    if (key == ComputerKeyboardMap.metronome) {
      if (down) {
        controller.metronomeController.toggleRunning();
      }
      return KeyEventResult.handled;
    }
    final note = ComputerKeyboardMap.notes[key];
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

  Widget soundControls(SynthChannelEntity channel, String title) {
    final sound = controller.soundController;
    final presets = sound.soundPresetsController;
    return SoundChannelControlsButtonComponent(
      soundStore: sound.store,
      presetsStore: presets.store,
      channel: channel,
      title: title,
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

  Future<void> openLevels() => showDialog<void>(
    context: context,
    builder: (dialogContext) => LevelsDialogComponent(
      store: controller.levelsController.store,
      onOpen: (level) {
        Navigator.of(dialogContext).pop();
        unawaited(controller.openLevel(level));
      },
    ),
  );

  Future<void> openSettings() {
    final outputs = controller.audioOutputController.store;
    final settings = controller.settingsController;
    final account = controller.accountController;
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => SettingsDialogComponent(
        children: [
          ValueListenableBuilder(
            valueListenable: account.store,
            builder: (context, state, child) => switch (state) {
              AccountStoreInitialState() => const SizedBox.shrink(),
              AccountStoreLoadingState() => const AccountLoadingComponent(),
              AccountStoreFailureState(:final failure) =>
                AccountFailureComponent(failure: failure),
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
          ),
          const Divider(),
          ListenableBuilder(
            listenable: outputs,
            builder: (context, child) => SettingsOutputComponent(
              outputs: outputs.outputs,
              selected: outputs.selected,
              failure: outputs.failure,
              onOpen: outputs.listed
                  ? controller.audioOutputController.refresh
                  : null,
              onSelect: outputs.listed ? controller.selectOutput : null,
            ),
          ),
          ValueListenableBuilder(
            valueListenable: settings.store,
            builder: (context, state, child) => switch (state) {
              SettingsStoreInitialState() => const SizedBox.shrink(),
              SettingsStoreLoadingState() => const SettingsLoadingComponent(),
              SettingsStoreFailureState(:final failure) =>
                SettingsFailureComponent(failure: failure),
              SettingsStoreSuccessState(:final settings) =>
                SettingsSuccessComponent(
                  settings: settings,
                  onThemeMode: controller.settingsController.setThemeMode,
                  onLanguage: controller.settingsController.setLanguage,
                  onNaming: controller.setNaming,
                  onReverbAdded: controller.setReverbAdded,
                ),
            },
          ),
        ],
      ),
    );
  }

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
    final shortcuts = controller.midiShortcutsController;
    return ValueListenableBuilder(
      valueListenable: controller.settingsController.store,
      builder: (context, state, child) {
        final noteNames =
            switch (controller.settingsController.settings.naming) {
              NoteNamingEnum.letters => l10n.c_d_e_f_g_a_b.split(','),
              NoteNamingEnum.solfege => l10n.do_re_mi_fa_sol_la_si.split(','),
            };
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
                              soundControls: soundControls,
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
                              onMetronomeSync: controller.toggleMetronomeSync,
                              onLoopStart: playAlong.setLoopStart,
                              onLoopEnd: playAlong.setLoopEnd,
                              onClearLoop: playAlong.clearLoop,
                              onExport: playAlong.exportLoop,
                              onStartOver: playAlong.startOver,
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
                              onBeatsPerBarChanged: metronome.setBeatsPerBar,
                              onTickSoundChanged: metronome.setTickSound,
                              onVolumeChanged: metronome.setVolume,
                            ),
                            ScoringResultComponent(
                              songStore: playAlong.store,
                              store: controller.scoringController.store,
                              onSave: controller.saveResult,
                              onAgain: playAlong.startOver,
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
                                        soundStore: sound.store,
                                        heldNotesStore:
                                            controller.heldNotesStore,
                                        midiInputStore: midiInput.store,
                                        microphoneInputStore: microphone.store,
                                        shellStore: shell,
                                      ),
                                      instrument: ShellInstrumentViewComponent(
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
                          ],
                        ),
                      ),
                      ListenableBuilder(
                        listenable: shell,
                        builder: (context, child) => PracticePanelComponent(
                          open: shell.practicePanelOpen,
                          tab: shell.practiceTab,
                          onTab: controller.showPracticeTab,
                          onClose: controller.togglePracticePanel,
                          input: PracticeInputSectionComponent(
                            noteNames: noteNames,
                            midiInputStore: midiInput.store,
                            microphoneStore: microphone.store,
                            tunerStore: microphone.tunerStore,
                            shortcutsStore: shortcuts.store,
                            onConnect: midiInput.connect,
                            onDisconnect: midiInput.disconnect,
                            onMicrophone: (on) =>
                                controller.setMicrophone(listening: on),
                            onOpenMicrophones: microphone.refresh,
                            onSelectMicrophone: controller.selectMicrophone,
                            onTogglePitchSettings:
                                microphone.togglePitchSettings,
                            onPitchSettings: microphone.setPitchSettings,
                            onLearnShortcut: shortcuts.learn,
                            onClearShortcut: shortcuts.clear,
                          ),
                          sound: PracticeSoundSectionComponent(
                            soundStore: sound.store,
                            microphoneStore: microphone.store,
                            songStore: playAlong.store,
                            onMatch: controller
                                .practiceController
                                .setMatchInstrument,
                            soundMenu: soundMenu(SynthChannelEntity.input),
                            soundControls: soundControls(
                              SynthChannelEntity.input,
                              l10n.sound,
                            ),
                            preset: SoundPresetBaseComponent(
                              soundStore: sound.store,
                              presetsStore: sound.soundPresetsController.store,
                              channel: SynthChannelEntity.input,
                            ),
                          ),
                          practice: PracticeSongComponent(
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
                            noSong: PracticeNoSongComponent(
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
                  onOpenSound: controller.toggleSoundTab,
                  onOpenSettings: openSettings,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
