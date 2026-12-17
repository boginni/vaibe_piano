import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/play_along_hands_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/song_place_entity.dart';

void main() {
  SongPlaceEntity place({double quarters = 0, double speed = 1}) =>
      SongPlaceEntity(
        quarters: quarters,
        loopStart: null,
        loopEnd: null,
        parts: const {'P1'},
        hands: PlayAlongHandsEnum.both,
        speed: speed,
        noteNames: false,
        zoom: 1,
      );

  test(
    'given two places that differ only in where the cursor is '
    'when their settings are compared '
    'then they are the same, though the places are not equal',
    () {
      expect(place(quarters: 4).hasSameSettingsAs(place(quarters: 12)), isTrue);
      expect(place(quarters: 4) == place(quarters: 12), isFalse);
    },
  );

  test(
    'given two places at different speeds '
    'when their settings are compared '
    'then they differ',
    () {
      expect(place(speed: 1).hasSameSettingsAs(place(speed: 0.5)), isFalse);
    },
  );
}
