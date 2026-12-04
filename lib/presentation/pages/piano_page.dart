import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/metronome_controller.dart';
import '../controllers/piano_controller.dart';
import '../widgets/metronome_bar.dart';
import '../widgets/midi_device_bar.dart';
import '../widgets/piano_controls_bar.dart';
import '../widgets/piano_keyboard.dart';

class PianoPage extends StatelessWidget {
  const PianoPage({
    super.key,
    required this.controller,
    required this.metronome,
  });

  final PianoController controller;
  final MetronomeController metronome;

  /// Computer keys laid out like a piano octave, starting at middle C.
  static final Map<PhysicalKeyboardKey, int> _keyNotes = {
    PhysicalKeyboardKey.keyA: 60,
    PhysicalKeyboardKey.keyW: 61,
    PhysicalKeyboardKey.keyS: 62,
    PhysicalKeyboardKey.keyE: 63,
    PhysicalKeyboardKey.keyD: 64,
    PhysicalKeyboardKey.keyF: 65,
    PhysicalKeyboardKey.keyT: 66,
    PhysicalKeyboardKey.keyG: 67,
    PhysicalKeyboardKey.keyY: 68,
    PhysicalKeyboardKey.keyH: 69,
    PhysicalKeyboardKey.keyU: 70,
    PhysicalKeyboardKey.keyJ: 71,
    PhysicalKeyboardKey.keyK: 72,
    PhysicalKeyboardKey.keyO: 73,
    PhysicalKeyboardKey.keyL: 74,
    PhysicalKeyboardKey.keyP: 75,
    PhysicalKeyboardKey.semicolon: 76,
  };

  static const _noteNames = [
    'C', 'C♯', 'D', 'D♯', 'E', 'F', 'F♯', 'G', 'G♯', 'A', 'A♯', 'B', //
  ];

  static String _noteName(int note) =>
      '${_noteNames[note % 12]}${note ~/ 12 - 1}';

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyRepeatEvent) return KeyEventResult.handled;
    final down = event is KeyDownEvent;

    if (event.physicalKey == PhysicalKeyboardKey.space) {
      controller.setPedal(pressed: down);
      return KeyEventResult.handled;
    }
    if (event.physicalKey == PhysicalKeyboardKey.keyM) {
      if (down) metronome.toggle();
      return KeyEventResult.handled;
    }
    final note = _keyNotes[event.physicalKey];
    if (note == null) return KeyEventResult.ignored;
    down ? controller.pressKey(note) : controller.releaseKey(note);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: MidiDeviceBar(controller: controller),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                child: MetronomeBar(controller: metronome),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                child: PianoControlsBar(controller: controller),
              ),
              Expanded(child: Center(child: _buildStatus(context))),
              LayoutBuilder(
                builder: (context, constraints) => SizedBox(
                  height: (constraints.maxWidth / 52 * 6).clamp(120.0, 280.0),
                  child: PianoKeyboard(
                    pressedNotes: controller.pressedNotes,
                    onKeyDown: controller.pressKey,
                    onKeyUp: controller.releaseKey,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatus(BuildContext context) {
    final theme = Theme.of(context);
    final error = controller.error;

    if (controller.status == InstrumentStatus.loading) {
      return const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading instruments…'),
        ],
      );
    }
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          error,
          textAlign: TextAlign.center,
          style: TextStyle(color: theme.colorScheme.error),
        ),
      );
    }
    if (controller.pressedNotes.isEmpty) {
      return Text(
        'Play your MIDI keyboard, click the keys, or use A–; on your '
        'computer keyboard (space is the sustain pedal, M the metronome).',
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }
    final notes = controller.pressedNotes.toList()..sort();
    return Text(
      notes.map(_noteName).join('  '),
      style: theme.textTheme.displayMedium?.copyWith(
        color: theme.colorScheme.primary,
      ),
    );
  }
}
