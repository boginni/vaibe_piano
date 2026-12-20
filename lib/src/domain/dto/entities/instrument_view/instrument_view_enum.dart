import 'bowed_strings_entity.dart';

enum InstrumentViewEnum {
  piano,
  violin,
  viola;

  BowedStringsEntity? get strings => switch (this) {
    piano => null,
    violin => BowedStringsEntity.violin,
    viola => BowedStringsEntity.viola,
  };
}
