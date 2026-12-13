import '../sound/sound_entity.dart';
import 'midi_trigger_entity.dart';

/// A hot key that changes the player's sound: its instrument, its preset, or
/// both; what is null stays as it is.
final class SoundShortcutEntity {
  const SoundShortcutEntity({
    required this.id,
    this.trigger,
    this.soundId,
    this.soundName,
    this.preset,
  });

  final int id;
  final MidiTriggerEntity? trigger;
  final String? soundId;
  final String? soundName;
  final String? preset;

  /// The sound among those of the SoundFont, which may have changed since.
  SoundEntity? among(List<SoundEntity> sounds) {
    final named = sounds.where((s) => s.name == soundName);

    return named.where((s) => s.id == soundId).firstOrNull ?? named.firstOrNull;
  }

  SoundShortcutEntity withTrigger(MidiTriggerEntity? trigger) =>
      SoundShortcutEntity(
        id: id,
        trigger: trigger,
        soundId: soundId,
        soundName: soundName,
        preset: preset,
      );

  SoundShortcutEntity withSound(SoundEntity? sound) => SoundShortcutEntity(
    id: id,
    trigger: trigger,
    soundId: sound?.id,
    soundName: sound?.name,
    preset: preset,
  );

  SoundShortcutEntity withPreset(String? preset) => SoundShortcutEntity(
    id: id,
    trigger: trigger,
    soundId: soundId,
    soundName: soundName,
    preset: preset,
  );
}
