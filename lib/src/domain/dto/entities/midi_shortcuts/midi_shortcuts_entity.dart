import 'midi_shortcut_enum.dart';
import 'midi_shortcut_slot_entity.dart';
import 'midi_trigger_entity.dart';
import 'sound_shortcut_entity.dart';

class MidiShortcutsEntity {
  const MidiShortcutsEntity({this.actions = const {}, this.sounds = const []});

  final Map<MidiShortcutEnum, MidiTriggerEntity> actions;
  final List<SoundShortcutEntity> sounds;

  MidiShortcutsEntity movingTrigger(
    MidiTriggerEntity trigger, {
    required MidiShortcutSlotEntity targetSlot,
  }) => _freeingTrigger(trigger)._givingSlot(targetSlot, trigger);

  MidiShortcutsEntity clearing(MidiShortcutSlotEntity slot) =>
      _givingSlot(slot, null);

  MidiShortcutsEntity _givingSlot(
    MidiShortcutSlotEntity slot,
    MidiTriggerEntity? trigger,
  ) => switch (slot) {
    ActionSlotEntity(:final action) => _givingAction(action, trigger),
    SoundSlotEntity(:final soundId) => _givingSound(soundId, trigger),
  };

  MidiShortcutsEntity _freeingTrigger(MidiTriggerEntity trigger) {
    final keptActions = {...actions}
      ..removeWhere((_, actionTrigger) => actionTrigger == trigger);
    final keptSounds = [
      for (final sound in sounds)
        sound.trigger == trigger ? sound.withTrigger(null) : sound,
    ];

    return MidiShortcutsEntity(actions: keptActions, sounds: keptSounds);
  }

  MidiShortcutsEntity _givingAction(
    MidiShortcutEnum action,
    MidiTriggerEntity? trigger,
  ) {
    final newActions = {...actions}..remove(action);

    if (trigger != null) {
      newActions[action] = trigger;
    }

    return MidiShortcutsEntity(actions: newActions, sounds: sounds);
  }

  MidiShortcutsEntity _givingSound(int soundId, MidiTriggerEntity? trigger) =>
      MidiShortcutsEntity(
        actions: actions,
        sounds: [
          for (final sound in sounds)
            sound.id == soundId ? sound.withTrigger(trigger) : sound,
        ],
      );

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
    sounds: sounds.where((shortcut) => shortcut.id != sound).toList(),
  );
}
