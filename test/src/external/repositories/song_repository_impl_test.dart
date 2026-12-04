import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/failures/song_failure.dart';
import 'package:vaibe_piano/src/external/datasources/song_file_datasource.dart';
import 'package:vaibe_piano/src/external/dto/models/song_formats/music_xml_song_format.dart';
import 'package:vaibe_piano/src/external/dto/models/song_formats/sheet_json_song_format.dart';
import 'package:vaibe_piano/src/external/repositories/song_repository_impl.dart';

import '../../fixtures/music_xml_fixture.dart';

class _FakeSongFileDatasource implements SongFileDatasource {
  List<String>? offered;

  @override
  Future<String?> pick({
    required String label,
    required List<String> extensions,
  }) async {
    offered = extensions;
    return '/scores/minuet.MUSICXML';
  }

  @override
  Future<Uint8List> read(String path) async => utf8.encode(musicXmlFixture());
}

void main() {
  late _FakeSongFileDatasource files;
  late SongRepositoryImpl repository;

  setUp(() {
    files = _FakeSongFileDatasource();
    repository = SongRepositoryImpl(files, const [
      MusicXmlSongFormat(),
      SheetJsonSongFormat(),
    ]);
  });

  test(
    'given two formats '
    'when a file is picked '
    'then the dialog offers every extension they read',
    () async {
      await repository.pick(label: 'Scores');

      expect(files.offered, ['mxl', 'musicxml', 'xml', 'json']);
    },
  );

  test(
    'given a MusicXML file '
    'when it loads '
    'then the format for its extension reads it, whatever its case',
    () async {
      final result = await repository.load('/scores/minuet.MUSICXML');

      expect(result.success.title, 'Minuet');
    },
  );

  test(
    'given a file no format reads '
    'when it loads '
    'then it fails with its path',
    () async {
      final result = await repository.load('/scores/minuet.pdf');

      expect(
        (result.failure as SongLoadFailure).path,
        '/scores/minuet.pdf',
      );
    },
  );
}
