import 'midi_shortcut_enum.dart';
import 'midi_shortcut_slot_entity.dart';
import 'midi_trigger_entity.dart';
import 'sound_shortcut_entity.dart';

class MidiShortcutsEntity {
  const MidiShortcutsEntity({this.actions = const {}, this.sounds = const []});

  final Map<MidiShortcutEnum, MidiTriggerEntity> actions;
  final List<SoundShortcutEntity> sounds;

  /// One trigger does one thing: it is taken from whatever had it.
  MidiShortcutsEntity setting(
    MidiShortcutSlotEntity slot,
    MidiTriggerEntity? trigger,
  ) {
    final slotAction = slot is ActionSlotEntity ? slot.action : null;

    return MidiShortcutsEntity(
      actions: {
        for (final MapEntry(:key, :value) in actions.entries)
          if (key != slotAction && value != trigger) key: value,
        if (slot case ActionSlotEntity(:final action)) action: ?trigger,
      },
      sounds: [
        for (final sound in sounds)
          SoundSlotEntity(sound.id) == slot
              ? sound.withTrigger(trigger)
              : trigger != null && sound.trigger == trigger
              ? sound.withTrigger(null)
              : sound,
      ],
    );
  }

  MidiShortcutsEntity adding(SoundShortcutEntity sound) =>
      MidiShortcutsEntity(actions: actions, sounds: [...sounds, sound]);

  MidiShortcutsEntity replacing(SoundShortcutEntity sound) =>
      MidiShortcutsEntity(
        actions: actions,
        sounds: [
          for (final shortcut in sounds)
            shortcut.id == sound.id ? sound : shortcut,
        ],
      );

  MidiShortcutsEntity without(int sound) => MidiShortcutsEntity(
    actions: actions,
    sounds: [
      for (final shortcut in sounds)
        if (shortcut.id != sound) shortcut,
    ],
  );
}
