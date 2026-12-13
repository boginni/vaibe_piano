import '../../../domain/dto/entities/levels/level_entity.dart';
import '../../../domain/dto/entities/levels/level_instrument_enum.dart';
import '../../../domain/dto/entities/levels/level_tier_enum.dart';

class LevelModel extends LevelEntity {
  const LevelModel({
    required super.id,
    required super.number,
    required super.title,
    required super.composer,
    required super.tier,
    required super.toleranceSeconds,
    required super.file,
    super.instrument,
  });

  factory LevelModel.fromJson(
    Map<String, dynamic> json, {
    required int number,
  }) => LevelModel(
    id: json['id'] as String,
    number: number,
    title: json['title'] as String,
    composer: json['composer'] as String,
    tier: LevelTierEnum.values.byName(json['tier'] as String),
    toleranceSeconds: (json['tolerance'] as num).toDouble(),
    file: json['file'] as String,
    instrument:
        LevelInstrumentEnum.values.asNameMap()[json['instrument']] ??
        LevelInstrumentEnum.piano,
  );
}
