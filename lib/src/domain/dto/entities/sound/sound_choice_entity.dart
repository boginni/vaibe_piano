import 'sound_control_enum.dart';
import 'sound_entity.dart';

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

  final String? preset;

  final bool matching;

  SoundEntity? findIn(List<SoundEntity> sounds) {
    final named = sounds.where((s) => s.name == soundName);

    return named.where((s) => s.id == soundId).firstOrNull ?? named.firstOrNull;
  }
}
