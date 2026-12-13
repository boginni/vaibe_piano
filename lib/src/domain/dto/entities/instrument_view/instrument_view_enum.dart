import 'bowed_strings_entity.dart';

enum InstrumentViewEnum {
  piano,
  violin,
  viola;

  /// The fingerboard drawn for a bowed instrument; null for the piano.
  BowedStringsEntity? get strings => switch (this) {
    piano => null,
    violin => BowedStringsEntity.violin,
    viola => BowedStringsEntity.viola,
  };
}
