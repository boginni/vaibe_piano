import 'package:custom_go_router/custom_go_router.dart';

import 'dart:async';

import 'dart:ui' show AppExitResponse;

import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:media_playback_components/media_playback_components.dart';
import 'package:flutter/services.dart';

import '../../app/extensions/picker_texts_extensions.dart';
import '../../../domain/dto/entities/sound/sound_control_enum.dart';
import '../../input/components/computer_keyboard_layout.dart';
import '../../blank_sheet/components/blank_sheet_component.dart';
import '../../play_along/components/play_along_session_controls_component.dart';
import '../../play_along/components/play_along_recent_component.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../settings/controllers/settings_tab_enum.dart';
import '../components/shell_instrument_view_component.dart';
import '../components/shell_note_effects_component.dart';
import '../../sound/components/sound_instrument_cards_component.dart';
import '../components/shell_layout_component.dart';
import '../components/shell_metronome_panel_component.dart';
import '../../practice/components/practice_panel_component.dart';
import '../components/shell_playback_panel_component.dart';
import '../components/shell_sheet_panel_component.dart';
import '../components/shell_song_bar_component.dart';
import '../../song_view/components/song_view_component.dart';
import '../../sound/components/sound_channel_controls_button_component.dart';
import '../../sound/components/sound_channel_menu_component.dart';
import '../../levels/components/levels_dialog_component.dart';
import '../../practice/components/practice_pick_component.dart';
import '../../practice/components/practice_song_component.dart';
import '../../scoring/components/scoring_result_component.dart';
import '../../app/extensions/note_naming_extensions.dart';
import '../../sound/pages/sound_channel_controls_page.dart';
import 'settings/shell_settings_page.dart';
import '../components/shell_status_bar_component.dart';
import '../components/shell_status_component.dart';
import '../components/shell_view_panel_component.dart';
import '../../practice/components/practice_your_parts_component.dart';
import '../controllers/shell_controller.dart';

class ShellPage extends StatefulWidget {
  const ShellPage({
    super.key,
    required this.controller,
    this.computerKeyboard = const ComputerKeyboardLayout(),
  });

  final ShellController controller;
  final ComputerKeyboardLayout computerKeyboard;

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

    if (plays && key == widget.computerKeyboard.pedal) {
      controller.setPedal(pressed: down);
      return KeyEventResult.handled;
    }

    if (key == widget.computerKeyboard.metronome) {
      if (down) {
        controller.metronomeController.toggleRunning();
      }

      return KeyEventResult.handled;
    }

    final note = plays ? widget.computerKeyboard.noteOf(key) : null;

    if (note == null) {
      return KeyEventResult.ignored;
    }

    down ? controller.pressKey(note) : controller.releaseKey(note);

    return KeyEventResult.handled;
  }

  Future<void> openLevels() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return LevelsDialogComponent(
          store: controller.levelsController.store,
          current: switch (controller.playAlongController.store.state) {
            PlayAlongStoreSuccessState(:final level) => level,
            _ => null,
          },
          preview: (level) {
            return MediaPreviewView(
              media: MediaEntity.ofPath(level.filePath),
              controller: controller.previewPlayer,
              texts: context.mediaPreviewTexts,
            );
          },
          onOpen: (level) {
            Navigator.of(dialogContext).pop();

            unawaited(controller.openLevel(level));
          },
        );
      },
    );

    controller.previewPlayer.stop();
  }

  /// On a tab, or where it was left.
  Future<void> openSettings([SettingsTabEnum? tab]) async {
    if (tab != null) {
      controller.showSettingsTab(tab);
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return ShellSettingsPage(
          controller: controller,
          onKeyEvent: onKey,
          onOpenRoute: (route) {
            Navigator.of(dialogContext).pop();

            unawaited(context.pushRoute(route));
          },
        );
      },
    );

    controller.leaveSettingsTab();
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

    return ValueListenableBuilder(
      valueListenable: controller.settingsController.store,
      builder: (context, state, child) {
        final noteNames = controller.settingsController.settings.naming
            .noteNames(context);

        return Scaffold(
          onDrawerChanged: (open) {
            if (!open) {
              controller.previewPlayer.stop();
            }
          },
          drawer: ValueListenableBuilder(
            valueListenable: playAlong.recentStore,
            builder: (context, recentSongs, child) {
              return PlayAlongRecentComponent(
                recent: recentSongs,
                onOpenFile: () => controller.openSong(label: l10n.scores),
                onOpen: controller.openRecentSong,
                onForget: playAlong.forget,
                preview: (song) {
                  return MediaPreviewView(
                    media: MediaEntity.ofPath(song.path),
                    controller: controller.previewPlayer,
                    texts: context.mediaPreviewTexts,
                  );
                },
              );
            },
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
                              soundMenu: (channel) {
                                return SoundChannelMenuComponent(
                                  soundStore: sound.store,
                                  channel: channel,
                                  onSelect: (choice) =>
                                      sound.selectSound(channel, choice),
                                  onChooseSoundFont: () =>
                                      controller.pickAndOpenSoundFont(
                                        label: l10n.soundfonts,
                                      ),
                                  onUseSoundFont: controller.openSoundFont,
                                );
                              },
                              soundControls: (channel, title) {
                                return SoundChannelControlsButtonComponent(
                                  title: title,
                                  controls: SoundChannelControlsPage(
                                    controller: sound,
                                    channel: channel,
                                  ),
                                );
                              },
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
                                builder: (context, child) {
                                  return ShellLayoutComponent(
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
                                            onPause:
                                                controller.togglePlayAlongPause,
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
                                        ),
                                        onAdvance: controller.advanceBlankSheet,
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
                                      heldNotesStore: controller.heldNotesStore,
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
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      ListenableBuilder(
                        listenable: shell,
                        builder: (context, child) {
                          return PracticePanelComponent(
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
                              onRestartOnMistakes:
                                  playAlong.setRestartOnMistakes,
                              onMode: playAlong.setPracticeMode,
                              onDeleteAttempt: controller.deleteAttempt,
                            ),
                          );
                        },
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
