import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/midi_shortcuts/midi_trigger_entity.dart';
import '../../app/extensions/midi_shortcut_extensions.dart';

class MidiShortcutKeyComponent extends StatelessWidget {
  const MidiShortcutKeyComponent({
    super.key,
    required this.trigger,
    required this.learning,
    required this.noteNames,
    required this.onLearn,
    required this.onClear,
  });

  final MidiTriggerEntity? trigger;
  final bool learning;
  final List<String> noteNames;
  final VoidCallback onLearn;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final trigger = this.trigger;

    if (learning) {
      return InputChip(
        label: Text(l10n.press_it_on_the_keyboard),
        selected: true,
        showCheckmark: false,
        onPressed: onLearn,
      );
    }

    if (trigger == null) {
      return ActionChip(label: Text(l10n.set), onPressed: onLearn);
    }

    return InputChip(
      label: Text(trigger.label(context, noteNames)),
      tooltip: l10n.tap_to_change_it,
      onPressed: onLearn,
      onDeleted: onClear,
    );
  }
}
