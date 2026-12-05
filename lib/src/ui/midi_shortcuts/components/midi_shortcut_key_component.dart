import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

// The MIDI key given to a shortcut: none yet, waiting for one, or its name.
class MidiShortcutKeyComponent extends StatelessWidget {
  const MidiShortcutKeyComponent({
    super.key,
    required this.keyName,
    required this.learning,
    required this.onLearn,
    required this.onClear,
  });

  final String? keyName;
  final bool learning;
  final VoidCallback onLearn;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = keyName;
    if (learning) {
      return InputChip(
        avatar: const Icon(Icons.piano),
        label: Text(l10n.press_a_midi_key),
        selected: true,
        showCheckmark: false,
        onPressed: onLearn,
      );
    }
    if (name == null) {
      return IconButton(
        tooltip: l10n.set_a_midi_key_that_starts_over,
        onPressed: onLearn,
        icon: const Icon(Icons.piano_outlined),
      );
    }
    return InputChip(
      avatar: const Icon(Icons.piano),
      label: Text(name),
      tooltip: l10n.the_midi_key_that_starts_over_tap_to_change_it,
      onPressed: onLearn,
      onDeleted: onClear,
    );
  }
}
