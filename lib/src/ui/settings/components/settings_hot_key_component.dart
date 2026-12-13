import 'package:flutter/material.dart';

import '../../../domain/dto/entities/midi_shortcuts/midi_shortcut_slot_entity.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_trigger_entity.dart';
import '../../midi_shortcuts/components/midi_shortcut_key_component.dart';

class SettingsHotKeyComponent extends StatelessWidget {
  const SettingsHotKeyComponent({
    super.key,
    required this.slot,
    required this.trigger,
    required this.learningSlot,
    required this.noteNames,
    required this.onLearn,
    required this.onClear,
  });

  final MidiShortcutSlotEntity slot;
  final MidiTriggerEntity? trigger;
  final MidiShortcutSlotEntity? learningSlot;
  final List<String> noteNames;
  final ValueChanged<MidiShortcutSlotEntity> onLearn;
  final ValueChanged<MidiShortcutSlotEntity> onClear;

  @override
  Widget build(BuildContext context) {
    return MidiShortcutKeyComponent(
      trigger: trigger,
      learning: learningSlot == slot,
      noteNames: noteNames,
      onLearn: () => onLearn(slot),
      onClear: () => onClear(slot),
    );
  }
}
