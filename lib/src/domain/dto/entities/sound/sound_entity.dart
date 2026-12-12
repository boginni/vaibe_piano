import 'sound_family_enum.dart';

class SoundEntity {
  const SoundEntity({
    required this.id,
    required this.name,
    required this.family,
    this.bank,
  });

  static const synthPiano = SoundEntity(
    id: 'synth',
    name: 'Synth piano',
    family: SoundFamilyEnum.builtIn,
  );

  final String id;
  final String name;
  final SoundFamilyEnum family;

  final int? bank;

  @override
  bool operator ==(Object other) => other is SoundEntity && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
