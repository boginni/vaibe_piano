import 'sound_control_enum.dart';
import 'sound_entity.dart';

// The player's sound as it was left, to start from it next time.
class SoundChoiceEntity {
  const SoundChoiceEntity({
    required this.soundId,
    required this.soundName,
    required this.controls,
    this.preset,
    this.matching = false,
  });

  final String soundId;
  final String soundName;
  final Map<SoundControlEnum, double> controls;

  // The preset the controls started from.
  final String? preset;

  // Whether it follows the instrument played of the song open.
  final bool matching;

  // The sound among those of the SoundFont, which may have changed since:
  // its place in it when the name there still fits, else its name.
  SoundEntity? findIn(List<SoundEntity> sounds) {
    final named = sounds.where((s) => s.name == soundName);
    return named.where((s) => s.id == soundId).firstOrNull ?? named.firstOrNull;
  }
}
