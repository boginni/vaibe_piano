import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../devices/components/audio_output_menu_component.dart';
import '../../devices/components/midi_input_component.dart';
import '../../devices/controllers/audio_output_store.dart';
import '../../devices/controllers/midi_input_store.dart';
import '../../metronome/components/metronome_component.dart';
import '../../metronome/controllers/metronome_store.dart';
import '../components/computer_keyboard_map.dart';
import '../components/instrument_menu_component.dart';
import '../components/piano_controls_component.dart';
import '../components/piano_failure_component.dart';
import '../components/piano_keyboard_widget.dart';
import '../components/piano_loading_component.dart';
import '../components/piano_ready_component.dart';
import '../components/sustain_pedal_widget.dart';
import '../controllers/piano_controller.dart';
import '../controllers/piano_store.dart';

class PianoPage extends StatefulWidget {
  const PianoPage({super.key, required this.controller});

  final PianoController controller;

  @override
  State<PianoPage> createState() => _PianoPageState();
}

class _PianoPageState extends State<PianoPage> {
  PianoController get controller => widget.controller;

  PianoStore get store => controller.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      init();
    });
  }

  Future<void> init() async {
    await controller.init();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  KeyEventResult onKey(FocusNode node, KeyEvent event) {
    if (event is KeyRepeatEvent) {
      return KeyEventResult.handled;
    }
    final down = event is KeyDownEvent;
    final key = event.physicalKey;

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

    return Scaffold(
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
                  ValueListenableBuilder(
                    valueListenable: store,
                    builder: (context, state, child) => switch (state) {
                      PianoStoreReadyState() => InstrumentMenuComponent(
                        instruments: state.instruments,
                        current: state.loadingInstrument ?? state.instrument,
                        loading: state.loadingInstrument != null,
                        onSelect: controller.selectInstrument,
                      ),
                      _ => const InstrumentMenuComponent(
                        instruments: [],
                        current: null,
                        loading: false,
                        onSelect: null,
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
            Padding(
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
            ValueListenableBuilder(
              valueListenable: store,
              builder: (context, state, child) => Expanded(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                      child: switch (state) {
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
                    Expanded(
                      child: Center(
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
                    ),
                    LayoutBuilder(
                      builder: (context, constraints) => SizedBox(
                        height: (constraints.maxWidth / 52 * 6).clamp(
                          120.0,
                          280.0,
                        ),
                        child: PianoKeyboardWidget(
                          pressedNotes: switch (state) {
                            PianoStoreReadyState() => state.pressedNotes,
                            _ => const {},
                          },
                          onKeyDown: controller.pressKey,
                          onKeyUp: controller.releaseKey,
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
