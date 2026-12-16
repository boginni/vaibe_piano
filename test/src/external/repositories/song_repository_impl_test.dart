import 'dart:convert';

import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_io/platform_io.dart';
import 'package:vaibe_piano/src/external/datasources/levels_datasource.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaibe_piano/src/domain/failures/song_failure.dart';
import 'package:vaibe_piano/src/external/datasources/recent_songs_datasource.dart';
import 'package:vaibe_piano/src/external/datasources/song_file_datasource.dart';
import 'package:vaibe_piano/src/external/dto/models/song_formats/music_xml_song_format.dart';
import 'package:vaibe_piano/src/external/dto/models/song_formats/sheet_json_song_format.dart';
import 'package:vaibe_piano/src/external/repositories/song_repository_impl.dart';

import '../../fixtures/music_xml_fixture.dart';

class _FakeSongFileDatasource implements SongFileDatasource {
  @override
  FilePicker get picker => throw UnimplementedError();

  @override
  FileSystemDatasource get files => throw UnimplementedError();

  List<String>? offered;
  String? openedIn;
  final Set<String> missing = {};

  @override
  Future<String?> pick({
    required String label,
    required List<String> extensions,
    String? initialDirectory,
  }) async {
    offered = extensions;
    openedIn = initialDirectory;
    return '/scores/minuet.MUSICXML';
  }

  @override
  Future<Uint8List> read(String path) async => missing.contains(path)
      ? throw Exception('No such file: $path')
      : utf8.encode(musicXmlFixture());

  @override
  bool exists(String path) => !missing.contains(path);

  @override
  bool folderExists(String path) => !missing.contains(path);
}

class _FakeRecentSongsDatasource implements RecentSongsDatasource {
  List<Map<String, dynamic>> saved = [];

  @override
  SharedPreferencesAsync get preferences => throw UnimplementedError();

  @override
  Future<List<Map<String, dynamic>>> read() async => saved;

  @override
  Future<void> write(List<Map<String, dynamic>> songs) async => saved = songs;

  bool? open;

  @override
  Future<bool?> readOpen() async => open;

  @override
  Future<void> writeOpen(bool open) async => this.open = open;
}

void main() {
  late _FakeSongFileDatasource files;
  late _FakeRecentSongsDatasource recentSongs;
  late SongRepositoryImpl repository;

  setUp(() {
    files = _FakeSongFileDatasource();
    recentSongs = _FakeRecentSongsDatasource();
    repository = SongRepositoryImpl(
      files,
      recentSongs,
      LevelsDatasource(rootBundle),
      const [
        MusicXmlSongFormat(),
        SheetJsonSongFormat(),
      ],
    );
  });

  Future<List<String>> recentPaths() async => [
    for (final s in (await repository.recent()).success) s.path,
  ];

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
    'given a score picked in a browser, a blob URL with its name after it '
    'when it loads '
    'then its format is found by that name, and it is not kept to reopen',
    () async {
      final result = await repository.load(
        'blob:https://vaibe-piano-online.web.app/3f2a#Minuet.musicxml',
      );

      expect(result.success.title, 'Minuet');
      expect(await recentPaths(), isEmpty);
    },
  );

  test(
    'given a file no format reads '
    'when it loads '
    'then it fails with its path',
    () async {
      final result = await repository.load('/scores/minuet.pdf');

      expect((result.failure as SongLoadFailure).path, '/scores/minuet.pdf');
    },
  );

  test(
    'given songs opened one after another, one twice '
    'when the recent songs are read '
    'then the latest comes first, once each',
    () async {
      await repository.load('/a/one.musicxml');
      await repository.load('/b/two.musicxml');
      await repository.load('/a/one.musicxml');

      expect(await recentPaths(), ['/a/one.musicxml', '/b/two.musicxml']);
      expect((await repository.recent()).success.first.title, 'Minuet');
    },
  );

  test(
    'given more songs than are kept '
    'when they are opened '
    'then only the latest ones are remembered',
    () async {
      for (var i = 0; i < repository.recentLimit + 3; i++) {
        await repository.load('/s/$i.musicxml');
      }

      final paths = await recentPaths();
      expect(paths, hasLength(repository.recentLimit));
      expect(paths.first, '/s/${repository.recentLimit + 2}.musicxml');
    },
  );

  test(
    'given a song opened before '
    'when the file dialog opens '
    'then it opens in the folder of that song, or the next one still there',
    () async {
      await repository.load('/old/one.musicxml');
      await repository.load('/new/two.musicxml');

      await repository.pick(label: 'Scores');
      expect(files.openedIn, '/new');

      files.missing.add('/new');
      await repository.pick(label: 'Scores');
      expect(files.openedIn, '/old');
    },
  );

  test(
    'given a recent song whose file is gone '
    'when it is opened '
    'then it fails and leaves the recent songs',
    () async {
      await repository.load('/a/one.musicxml');
      files.missing.add('/a/one.musicxml');

      final result = await repository.load('/a/one.musicxml');

      expect(result.isFailure, isTrue);
      expect(await recentPaths(), isEmpty);
    },
  );

  test(
    'given a recent song '
    'when it is forgotten '
    'then the others stay',
    () async {
      await repository.load('/a/one.musicxml');
      await repository.load('/b/two.musicxml');

      await repository.forget('/a/one.musicxml');

      expect(await recentPaths(), ['/b/two.musicxml']);
    },
  );

  test('given nothing kept about the song open '
      'when asked whether it was open '
      'then it was, so the latest song opens as before', () async {
    expect((await repository.wasOpen()).success, isTrue);
  });

  test('given a song closed '
      'when asked whether it was open '
      'then it was not', () async {
    await repository.closed();

    expect((await repository.wasOpen()).success, isFalse);
  });
}
