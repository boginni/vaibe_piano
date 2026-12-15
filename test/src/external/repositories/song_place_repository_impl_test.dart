import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/play_along_hands_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/practice_mode_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/song_place_entity.dart';
import 'package:vaibe_piano/src/external/datasources/song_places_datasource.dart';
import 'package:vaibe_piano/src/external/repositories/song_place_repository_impl.dart';

class _FakeSongPlacesDatasource implements SongPlacesDatasource {
  final Map<String, Map<String, dynamic>> saved = {};

  @override
  SharedPreferencesAsync get preferences => throw UnimplementedError();

  @override
  Future<Map<String, dynamic>?> read(String path) async => saved[path];

  @override
  Future<void> write(String path, Map<String, dynamic> place) async =>
      saved[path] = place;
}

void main() {
  final repository = SongPlaceRepositoryImpl(_FakeSongPlacesDatasource());

  test(
    'given a place kept for one song, with a loop, and one with none '
    'when they are read back '
    'then each comes back as it was, and an unknown song has none',
    () async {
      const looped = SongPlaceEntity(
        quarters: 12.5,
        loopStart: 8,
        loopEnd: 15,
        parts: {'P1', 'P2'},
        hands: PlayAlongHandsEnum.left,
        speed: 0.6,
        noteNames: true,
        zoom: 1.75,
        horizontal: true,
        leftHandHidden: true,
        hiddenParts: {'P2'},
        mode: PracticeModeEnum.live,
        accompaniment: true,
        restartOnMistakes: true,
        mutedParts: {'P3'},
      );
      const plain = SongPlaceEntity(
        quarters: 0,
        loopStart: null,
        loopEnd: null,
        parts: {'P1'},
        hands: PlayAlongHandsEnum.both,
        speed: 1,
        noteNames: false,
        zoom: 1,
      );
      await repository.save('/a.mxl', looped);
      await repository.save('/b.mxl', plain);

      expect((await repository.read('/a.mxl')).success, looped);
      expect((await repository.read('/b.mxl')).success, plain);
      expect((await repository.read('/c.mxl')).success, isNull);
    },
  );

  test(
    'given a place kept before hands, speed, note names and zoom were '
    'when it is read '
    'then as the app starts: both hands, written speed, no names, 100%',
    () async {
      final places = _FakeSongPlacesDatasource();
      places.saved['/old.mxl'] = {
        'quarters': 4,
        'loopStart': null,
        'loopEnd': null,
        'parts': ['P1'],
      };

      final read = (await SongPlaceRepositoryImpl(places).read('/old.mxl'))
          .success!;

      expect((read.hands, read.speed), (PlayAlongHandsEnum.both, 1.0));
      expect(
        (read.noteNames, read.zoom),
        (false, 1.0),
      );
      expect(
        (read.horizontal, read.rightHandHidden, read.leftHandHidden),
        (false, false, false),
      );
      expect(read.hiddenParts, isEmpty);
    },
  );
}
