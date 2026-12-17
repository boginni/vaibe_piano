import 'package:custom_go_router/custom_go_router.dart';

import 'dart:async';

import 'dart:ui' show AppExitResponse;

import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:media_playback_components/media_playback_components.dart';
import 'package:flutter/services.dart';

import '../../app/extensions/picker_texts_extensions.dart';
import '../../input/components/computer_keyboard_layout.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../settings/controllers/settings_tab_enum.dart';
import '../../levels/components/levels_dialog_component.dart';
import '../../sound/components/sound_font_preview_dialog_component.dart';
import '../../app/extensions/note_naming_extensions.dart';
import '../../../domain/dto/entities/app/tray_menu_entity.dart';
import 'settings/shell_settings_page.dart';
import '../components/shell_frame_component.dart';
import '../components/shell_status_bar_component.dart';
import '../controllers/shell_controller.dart';
import 'shell_panels_page.dart';
import 'shell_playback_page.dart';
import 'shell_practice_page.dart';
import 'shell_recent_songs_page.dart';
import 'shell_stage_page.dart';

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

    controller.soundFontController.previewController.store.addListener(
      showSoundFontPreview,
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
      trayMenu: TrayMenuEntity(
        tooltip: l10n.vaibe_piano,
        open: l10n.open_vaibe_piano,
        quit: l10n.quit_vaibe_piano,
      ),
    );
  }

  @override
  void dispose() {
    controller.soundFontController.previewController.store.removeListener(
      showSoundFontPreview,
    );
    lifecycle.dispose();
    controller.dispose();
    super.dispose();
  }

  KeyEventResult onKey(FocusNode node, KeyEvent event) {
    if (event is KeyRepeatEvent) {
      return KeyEventResult.handled;
    }

    final down = event is KeyDownEvent;
    final physicalKey = event.physicalKey;

    if (HardwareKeyboard.instance.isControlPressed) {
      final zoom = switch (event.logicalKey) {
        LogicalKeyboardKey.equal || LogicalKeyboardKey.numpadAdd =>
          controller.playAlongController.viewController.zoomIn,
        LogicalKeyboardKey.minus || LogicalKeyboardKey.numpadSubtract =>
          controller.playAlongController.viewController.zoomOut,
        LogicalKeyboardKey.digit0 =>
          controller.playAlongController.viewController.resetZoom,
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

    if (plays && physicalKey == widget.computerKeyboard.pedal) {
      controller.setPedal(pressed: down);
      return KeyEventResult.handled;
    }

    if (physicalKey == widget.computerKeyboard.metronome) {
      if (down) {
        controller.metronomeController.toggleRunning();
      }

      return KeyEventResult.handled;
    }

    final note = plays ? widget.computerKeyboard.noteOf(physicalKey) : null;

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

            unawaited(controller.songController.openLevel(level));
          },
        );
      },
    );

    controller.previewPlayer.stop();
  }

  /// Put up when a SoundFont is picked or given to the app; a second one
  /// shows in the same dialog.
  Future<void> showSoundFontPreview() async {
    final soundFonts = controller.soundFontController;

    final preview = soundFonts.previewController;

    if (preview.takeDialog() == false) {
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return SoundFontPreviewDialogComponent(
          store: preview.store,
          onStartHearing: (sound) => unawaited(preview.startHearing(sound)),
          onStopHearing: preview.stopHearing,
          onAdd: () {
            unawaited(soundFonts.add());
            Navigator.of(dialogContext).pop();
          },
          onClose: () => Navigator.of(dialogContext).pop(),
        );
      },
    );

    await soundFonts.closePreview();
  }

  /// On a tab, or where it was left.
  Future<void> openSettings([SettingsTabEnum? tab]) async {
    controller.showSettingsTab(tab ?? controller.store.settingsTab);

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
    final playAlong = controller.playAlongController;
    final sound = controller.soundController;
    final midiInput = controller.midiInputController;
    final microphone = controller.microphoneInputController;

    return ValueListenableBuilder(
      valueListenable: controller.settingsController.store,
      builder: (context, state, child) {
        final noteNames = controller.settingsController.settings.naming
            .noteNames(context);

        return Scaffold(
          onDrawerChanged: (open) {
            if (open == false) {
              controller.previewPlayer.stop();
            }
          },
          drawer: ShellRecentSongsPage(
            controller: controller,
          ),
          body: Focus(
            autofocus: true,
            onKeyEvent: onKey,
            child: Column(
              children: [
                Expanded(
                  child: ShellFrameComponent(
                    playbackPanel: ShellPlaybackPage(
                      controller: controller,
                    ),
                    center: Column(
                      children: [
                        ShellPanelsPage(
                          controller: controller,
                          onOpenLevels: openLevels,
                          onOpenSettings: openSettings,
                        ),
                        Expanded(
                          child: ShellStagePage(
                            controller: controller,
                            noteNames: noteNames,
                          ),
                        ),
                      ],
                    ),
                    shellStore: controller.store,
                    songStore: playAlong.store,
                    onCloseSidePanels:
                        controller.layoutController.closeSidePanels,
                    practicePanel: ShellPracticePage(
                      controller: controller,
                      onOpenLevels: openLevels,
                    ),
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
