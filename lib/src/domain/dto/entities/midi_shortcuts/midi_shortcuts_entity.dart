import 'midi_shortcut_enum.dart';
import 'midi_trigger_entity.dart';
import 'sound_shortcut_entity.dart';

// A hot key to set: an action's, or a sound's by its id.
typedef MidiShortcutSlot = ({MidiShortcutEnum? action, int? sound});

final class MidiShortcutsEntity {
  const MidiShortcutsEntity({this.actions = const {}, this.sounds = const []});

  final Map<MidiShortcutEnum, MidiTriggerEntity> actions;
  final List<SoundShortcutEntity> sounds;

  // One trigger does one thing: it is taken from whatever had it.
  MidiShortcutsEntity setting(
    MidiShortcutSlot slot,
    MidiTriggerEntity? trigger,
  ) => MidiShortcutsEntity(
    actions: {
      for (final MapEntry(:key, :value) in actions.entries)
        if (key != slot.action && value != trigger) key: value,
      ?slot.action: ?trigger,
    },
    sounds: [
      for (final sound in sounds)
        sound.id == slot.sound
            ? sound.withTrigger(trigger)
            : trigger != null && sound.trigger == trigger
            ? sound.withTrigger(null)
            : sound,
    ],
  );

  MidiShortcutsEntity adding(SoundShortcutEntity sound) =>
      MidiShortcutsEntity(actions: actions, sounds: [...sounds, sound]);

  MidiShortcutsEntity replacing(SoundShortcutEntity sound) =>
      MidiShortcutsEntity(
        actions: actions,
        sounds: [
          for (final s in sounds) s.id == sound.id ? sound : s,
        ],
      );

  MidiShortcutsEntity without(int sound) => MidiShortcutsEntity(
    actions: actions,
    sounds: [
      for (final s in sounds)
        if (s.id != sound) s,
    ],
  );
}
