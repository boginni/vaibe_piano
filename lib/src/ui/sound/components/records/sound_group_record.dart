import '../../../../domain/dto/entities/sound/sound_family_enum.dart';

final class SoundGroupRecord {
  const SoundGroupRecord({
    required this.family,
    this.bank,
  });

  final SoundFamilyEnum family;
  final int? bank;

  @override
  bool operator ==(Object other) =>
      other is SoundGroupRecord && other.family == family && other.bank == bank;

  @override
  int get hashCode => Object.hash(family, bank);
}
