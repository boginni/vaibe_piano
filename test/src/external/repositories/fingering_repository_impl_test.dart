import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaibe_piano/src/external/datasources/clipboard_datasource.dart';
import 'package:vaibe_piano/src/external/datasources/fingerings_datasource.dart';
import 'package:vaibe_piano/src/external/repositories/fingering_repository_impl.dart';

import '../../fixtures/song_fixture.dart';

class _FakeFingeringsDatasource implements FingeringsDatasource {
  final Map<String, Map<String, String>> saved = {};

  @override
  SharedPreferencesAsync get preferences => throw UnimplementedError();

  @override
  Future<Map<String, String>> read(String path) async => {...?saved[path]};

  @override
  Future<void> write(String path, Map<String, String> fingers) async =>
      saved[path] = fingers;
}

class _FakeClipboardDatasource implements ClipboardDatasource {
  String? text;

  @override
  Future<void> copy(String text) async => this.text = text;

  @override
  Future<String?> read() async => text;
}

void main() {
  late _FakeFingeringsDatasource saved;
  late _FakeClipboardDatasource clipboard;
  late FingeringRepositoryImpl repository;

  setUp(() {
    saved = _FakeFingeringsDatasource();
    clipboard = _FakeClipboardDatasource();
    repository = FingeringRepositoryImpl(saved, clipboard);
  });

  String? finger(dynamic song, int staff, int bar, int element) =>
      song.score.staves[staff].measures[bar][element].notes.first.fingering
          as String?;

  test(
    'given fingering pasted for bar 1, then bar 1 again and bar 2 '
    'when the song is opened again '
    'then it has both, the later finger kept where they overlap',
    () async {
      clipboard.text =
          'FINGERING\nRH bar 1 beat 1 C4: 1\nRH bar 1 beat 2 D4: 2';
      await repository.paste('/a.mxl', songFixture());
      clipboard.text =
          'FINGERING\nRH bar 1 beat 2 D4: 3\nLH bar 2 beat 1 G2: 1';
      final pasted = (await repository.paste('/a.mxl', songFixture())).success;

      final song = (await repository.apply('/a.mxl', songFixture())).success;

      expect(pasted.notes, 2);
      expect(finger(song, 0, 0, 0), '1');
      expect(finger(song, 0, 0, 1), '3');
      expect(finger(song, 1, 1, 0), '1');
      expect(
        finger(
          (await repository.apply('/b.mxl', songFixture())).success,
          0,
          0,
          0,
        ),
        isNull,
      );
    },
  );

  test(
    'given fingering kept '
    'when it is cleared '
    'then the song has none, now and when opened again',
    () async {
      clipboard.text = 'RH bar 1 beat 1 C4: 1';
      await repository.paste('/a.mxl', songFixture());

      final cleared = (await repository.clear('/a.mxl', songFixture())).success;

      expect(finger(cleared, 0, 0, 0), isNull);
      expect(
        finger(
          (await repository.apply('/a.mxl', songFixture())).success,
          0,
          0,
          0,
        ),
        isNull,
      );
    },
  );
}
