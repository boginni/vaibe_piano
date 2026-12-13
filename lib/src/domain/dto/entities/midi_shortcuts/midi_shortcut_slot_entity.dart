import 'midi_shortcut_enum.dart';

sealed class MidiShortcutSlotEntity {
  const MidiShortcutSlotEntity();
}

final class ActionSlotEntity extends MidiShortcutSlotEntity {
  const ActionSlotEntity(this.action);

  final MidiShortcutEnum action;

  @override
  bool operator ==(Object other) =>
      other is ActionSlotEntity && other.action == action;

  @override
  int get hashCode => action.hashCode;
}

final class SoundSlotEntity extends MidiShortcutSlotEntity {
  const SoundSlotEntity(this.soundId);

  final int soundId;

  @override
  bool operator ==(Object other) =>
      other is SoundSlotEntity && other.soundId == soundId;

  @override
  int get hashCode => soundId.hashCode;
}
