import 'dart:ui' show AppExitResponse;

import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../domain/dto/entities/midi_shortcut.dart';
import '../../../domain/dto/entities/note_name.dart';
import '../../devices/components/audio_output_menu_component.dart';
import '../../midi_shortcuts/components/midi_shortcut_key_component.dart';
import '../../sound_presets/components/sound_presets_component.dart';
import '../../devices/components/midi_input_component.dart';
import '../../devices/controllers/audio_output_store.dart';
import '../../devices/controllers/midi_input_store.dart';
import '../../metronome/components/metronome_component.dart';
import '../../metronome/controllers/metronome_store.dart';
import '../../play_along/components/play_along_bar_component.dart';
import '../../play_along/components/play_along_failure_component.dart';
import '../../play_along/components/play_along_recent_component.dart';
import '../../play_along/components/play_along_sheet_component.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../components/computer_keyboard_map.dart';
import '../components/instrument_menu_component.dart';
import '../components/piano_controls_component.dart';
import '../components/piano_failure_component.dart';
import '../components/piano_keyboard_widget.dart';
import '../components/piano_loading_component.dart';
import '../components/piano_panel_buttons_component.dart';
import '../components/piano_ready_component.dart';
import '../components/sustain_pedal_widget.dart';
import '../controllers/piano_controller.dart';
import '../controllers/piano_store.dart';
import '../controllers/piano_view_store.dart';

class PianoPage extends StatefulWidget {
  const PianoPage({super.key, required this.controller});

  final PianoController controller;

  @override
  State<PianoPage> createState() => _PianoPageState();
}

class _PianoPageState extends State<PianoPage> {
  PianoController get controller => widget.controller;

  PianoStore get store => controller.store;

  // Where practice is gets kept before the app quits.
  late final AppLifecycleListener lifecycle;

  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(
      onExitRequested: () async {
        await controller.playAlongController.keepPlace();
        return AppExitResponse.exit;
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      init();
    });
  }

  Future<void> init() async {
    final l10n = context.l10n;
    await Future.wait([
      controller.init(),
      controller.playAlongController.init(
        letterNames: l10n.c_d_e_f_g_a_b.split(','),
        solfegeNames: l10n.do_re_mi_fa_sol_la_si.split(','),
      ),
    ]);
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
        controller.metronomeController.toggle();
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

  @override
  Widget build(BuildContext context) {
    final midiInput = controller.midiInputController;
    final audioOutput = controller.audioOutputController;
    final metronome = controller.metronomeController;
    final playAlong = controller.playAlongController;
    final shortcuts = controller.midiShortcutsController;

    return Scaffold(
      drawer: ValueListenableBuilder(
        valueListenable: playAlong.recentStore,
        builder: (context, recent, child) => PlayAlongRecentComponent(
          recent: recent,
          onOpenFile: () => controller.openSong(label: context.l10n.scores),
          onOpen: controller.openRecentSong,
          onForget: playAlong.forget,
        ),
      ),
      body: Focus(
        autofocus: true,
        onKeyEvent: onKey,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Row(
                children: [
                  Expanded(
                    child: ValueListenableBuilder(
                      valueListenable: midiInput.store,
                      builder: (context, state, child) => switch (state) {
                        MidiInputStoreInitialState() ||
                        MidiInputStoreSuccessState() => MidiInputComponent(
                          status: state.status,
                          onConnect: midiInput.connect,
                          onDisconnect: midiInput.disconnect,
                        ),
                        MidiInputStoreFailureState(:final failure) =>
                          MidiInputComponent(
                            status: state.status,
                            failure: failure,
                            onConnect: midiInput.connect,
                            onDisconnect: midiInput.disconnect,
                          ),
                      },
                    ),
                  ),
                  IconButton(
                    tooltip: context.l10n.open_a_song,
                    onPressed: () =>
                        controller.openSong(label: context.l10n.scores),
                    icon: const Icon(Icons.library_music_outlined),
                  ),
                  Builder(
                    builder: (context) => IconButton(
                      tooltip: context.l10n.recent_songs,
                      onPressed: Scaffold.of(context).openDrawer,
                      icon: const Icon(Icons.history),
                    ),
                  ),
                  ListenableBuilder(
                    listenable: Listenable.merge([
                      controller.viewStore,
                      metronome.store,
                    ]),
                    builder: (context, child) => PianoPanelButtonsComponent(
                      panel: controller.viewStore.panel,
                      metronomeRunning:
                          metronome.store.state is MetronomeStoreRunningState,
                      onToggle: controller.togglePanel,
                    ),
                  ),
                  const SizedBox(width: 4),
                  ValueListenableBuilder(
                    valueListenable: store,
                    builder: (context, state, child) => switch (state) {
                      PianoStoreReadyState() => InstrumentMenuComponent(
                        instruments: state.instruments,
                        current: state.loadingInstrument ?? state.instrument,
                        loading: state.loadingInstrument != null,
                        onSelect: controller.selectInstrument,
                        onChooseSoundFont: () => controller.chooseSoundFont(
                          label: context.l10n.soundfonts,
                        ),
                      ),
                      _ => const InstrumentMenuComponent(
                        instruments: [],
                        current: null,
                        loading: false,
                        onSelect: null,
                        onChooseSoundFont: null,
                      ),
                    },
                  ),
                  const SizedBox(width: 4),
                  ValueListenableBuilder(
                    valueListenable: audioOutput.store,
                    builder: (context, state, child) => switch (state) {
                      AudioOutputStoreUnavailableState() =>
                        AudioOutputMenuComponent(
                          outputs: state.outputs,
                          selected: state.selected,
                          onOpen: null,
                          onSelect: null,
                        ),
                      AudioOutputStoreReadyState() => AudioOutputMenuComponent(
                        outputs: state.outputs,
                        selected: state.selected,
                        onOpen: audioOutput.refresh,
                        onSelect: controller.selectOutput,
                      ),
                      AudioOutputStoreFailureState(:final failure) =>
                        AudioOutputMenuComponent(
                          outputs: state.outputs,
                          selected: state.selected,
                          failure: failure,
                          onOpen: audioOutput.refresh,
                          onSelect: controller.selectOutput,
                        ),
                    },
                  ),
                  const SizedBox(width: 12),
                  ValueListenableBuilder(
                    valueListenable: store,
                    builder: (context, state, child) => SustainPedalWidget(
                      pressed: state is PianoStoreReadyState && state.pedalDown,
                    ),
                  ),
                ],
              ),
            ),
            ValueListenableBuilder(
              valueListenable: controller.viewStore,
              builder: (context, panel, child) => AnimatedSize(
                duration: const Duration(milliseconds: 200),
                alignment: Alignment.topCenter,
                child: switch (panel) {
                  null => const SizedBox(width: double.infinity),
                  PianoPanel.metronome => Padding(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                    child: ValueListenableBuilder(
                      valueListenable: metronome.store,
                      builder: (context, state, child) => MetronomeComponent(
                        settings: state.settings,
                        running: switch (state) {
                          MetronomeStoreStoppedState() => false,
                          MetronomeStoreRunningState() => true,
                        },
                        beat: switch (state) {
                          MetronomeStoreStoppedState() => null,
                          MetronomeStoreRunningState(:final beat) => beat,
                        },
                        onToggle: metronome.toggle,
                        onBpm: metronome.setBpm,
                        onBeatsPerBar: metronome.setBeatsPerBar,
                        onSound: metronome.setSound,
                        onVolume: metronome.setVolume,
                      ),
                    ),
                  ),
                  PianoPanel.controls => Padding(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ValueListenableBuilder(
                            valueListenable: store,
                            builder: (context, state, child) => switch (state) {
                              PianoStoreReadyState() => PianoControlsComponent(
                                controls: state.controls,
                                pitchBend: state.pitchBend,
                                onControl: controller.setControl,
                                onPitchBend: controller.setPitchBend,
                              ),
                              _ => const PianoControlsComponent(
                                controls: {},
                                pitchBend: 0,
                                onControl: null,
                                onPitchBend: null,
                              ),
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        ValueListenableBuilder(
                          valueListenable:
                              controller.soundPresetsController.store,
                          builder: (context, presets, child) =>
                              SoundPresetsComponent(
                                presets: presets,
                                onApply: controller.applyPreset,
                                onSave: (name) => controller
                                    .soundPresetsController
                                    .save(name, controller.controls),
                                onDelete:
                                    controller.soundPresetsController.delete,
                              ),
                        ),
                      ],
                    ),
                  ),
                },
              ),
            ),
            ValueListenableBuilder(
              valueListenable: store,
              builder: (context, state, child) => Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: ValueListenableBuilder(
                        valueListenable: playAlong.store,
                        builder: (context, song, child) => switch (song) {
                          PlayAlongStoreClosedState() => Center(
                            child: switch (state) {
                              PianoStoreInitialState() ||
                              PianoStoreLoadingState() =>
                                const PianoLoadingComponent(),
                              PianoStoreFailureState(:final failure) =>
                                PianoFailureComponent(failure: failure),
                              PianoStoreReadyState() => PianoReadyComponent(
                                pressedNotes: state.pressedNotes,
                                failure: state.failure,
                              ),
                            },
                          ),
                          PlayAlongStoreLoadingState() => const Center(
                            child: CircularProgressIndicator(),
                          ),
                          PlayAlongStoreFailureState(:final failure) => Center(
                            child: PlayAlongFailureComponent(
                              failure: failure,
                              onClose: controller.closeSong,
                            ),
                          ),
                          PlayAlongStoreReadyState() => Padding(
                            padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                            child: Column(
                              children: [
                                ListenableBuilder(
                                  listenable: Listenable.merge([
                                    playAlong.viewStore,
                                    metronome.store,
                                  ]),
                                  builder: (context, child) =>
                                      PlayAlongBarComponent(
                                        song: song.song,
                                        parts: song.parts,
                                        finished: song.finished,
                                        listening: song.listening,
                                        metronomeFollows: metronome.following,
                                        loopStart: song.loopStart,
                                        loopEnd: song.loopEnd,
                                        view: playAlong.viewStore.state,
                                        onTogglePart: playAlong.togglePart,
                                        onHands: playAlong.setHands,
                                        onOtherHand: playAlong.setOtherHand,
                                        onRestartOnMistakes:
                                            playAlong.setRestartOnMistakes,
                                        onLoopStart: playAlong.setLoopStart,
                                        onLoopEnd: playAlong.setLoopEnd,
                                        onClearLoop: playAlong.clearLoop,
                                        onExport: (export) async {
                                          final copied = context
                                              .l10n
                                              .copied_paste_it_where_you_like;
                                          final messenger =
                                              ScaffoldMessenger.of(
                                                context,
                                              );
                                          await playAlong.exportLoop(export);
                                          messenger.showSnackBar(
                                            SnackBar(content: Text(copied)),
                                          );
                                        },
                                        hasFingering: song.hasFingering,
                                        onFingering: playAlong.setFingering,
                                        onFingeringExplanation:
                                            playAlong.setFingeringExplanation,
                                        onAskFingering: playAlong.askFingering,
                                        onPasteFingering:
                                            playAlong.pasteFingering,
                                        onRetryFingering:
                                            playAlong.copyFingeringRetry,
                                        onClearFingering:
                                            playAlong.clearFingering,
                                        onListen: controller.toggleListening,
                                        onSpeed: controller.setPlayAlongSpeed,
                                        onMetronome:
                                            controller.toggleMetronomeSync,
                                        onNoteNames: playAlong.setNoteNames,
                                        onHorizontal: playAlong.setHorizontal,
                                        onShowHands: playAlong.showHands,
                                        onNaming: playAlong.setNaming,
                                        onZoomIn: playAlong.zoomIn,
                                        onZoomOut: playAlong.zoomOut,
                                        onResetZoom: playAlong.resetZoom,
                                        onStartOver: playAlong.startOver,
                                        startOverKey: ValueListenableBuilder(
                                          valueListenable: shortcuts.store,
                                          builder: (context, keys, child) =>
                                              MidiShortcutKeyComponent(
                                                keyName: switch (keys
                                                    .keys[MidiShortcut
                                                    .startOver]) {
                                                  final note? =>
                                                    NoteName.letter(
                                                      note,
                                                    ),
                                                  null => null,
                                                },
                                                learning:
                                                    keys.learning ==
                                                    MidiShortcut.startOver,
                                                onLearn: () => shortcuts.learn(
                                                  MidiShortcut.startOver,
                                                ),
                                                onClear: () => shortcuts.clear(
                                                  MidiShortcut.startOver,
                                                ),
                                              ),
                                        ),
                                        onClose: controller.closeSong,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Expanded(
                                  child: PlayAlongSheetComponent(
                                    scoreView: playAlong.scoreView,
                                    playhead: playAlong.cursor,
                                    parts: song.song.parts,
                                    onAdvance: controller.advancePlayAlong,
                                    onSeek: playAlong.seek,
                                    loopStart: song.loopStart,
                                    loopEnd: song.loopEnd,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        },
                      ),
                    ),
                    LayoutBuilder(
                      builder: (context, constraints) => SizedBox(
                        height: (constraints.maxWidth / 52 * 6).clamp(
                          120.0,
                          280.0,
                        ),
                        child: ListenableBuilder(
                          listenable: Listenable.merge([
                            playAlong.store,
                            playAlong.viewStore,
                          ]),
                          builder: (context, child) {
                            final song = playAlong.store.state;
                            return PianoKeyboardWidget(
                              pressedNotes: switch (state) {
                                PianoStoreReadyState() => state.pressedNotes,
                                _ => const {},
                              },
                              expectedNotes: switch (song) {
                                PlayAlongStoreReadyState() =>
                                  song.expectedNotes,
                                _ => const {},
                              },
                              wrongNotes: switch (song) {
                                PlayAlongStoreReadyState() => song.wrongNotes,
                                _ => const {},
                              },
                              fingers: switch (song) {
                                PlayAlongStoreReadyState()
                                    when playAlong.viewStore.state.fingering =>
                                  song.expectedFingers,
                                _ => const {},
                              },
                              onKeyDown: controller.pressKey,
                              onKeyUp: controller.releaseKey,
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
