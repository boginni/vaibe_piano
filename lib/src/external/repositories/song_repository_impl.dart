import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/levels/level_entity.dart';
import '../../domain/dto/entities/play_along/recent_song_entity.dart';
import '../../domain/dto/entities/play_along/song_entity.dart';
import '../../domain/failures/song_failure.dart';
import '../../domain/repositories/song_repository.dart';
import '../datasources/levels_datasource.dart';
import '../datasources/recent_songs_datasource.dart';
import '../datasources/song_file_datasource.dart';
import '../dto/models/recent_song_model.dart';
import '../dto/models/song_formats/song_format.dart';

class SongRepositoryImpl implements SongRepository {
  const SongRepositoryImpl(
    this.files,
    this.recentSongs,
    this.levels,
    this.formats,
  );

  static const recentLimit = 10;

  final SongFileDatasource files;
  final RecentSongsDatasource recentSongs;
  final LevelsDatasource levels;

  final List<SongFormat> formats;

  @override
  Future<Result<String?>> pick({required String label}) async {
    try {
      return Result.success(
        await files.pick(
          label: label,
          extensions: [for (final f in formats) ...f.extensions],
          initialDirectory: await _lastFolder(),
        ),
      );
    } catch (e, s) {
      return Result.failure(SongPickFailure(e, s));
    }
  }

  @override
  Future<Result<SongEntity>> load(String path) async {
    final name = path.split(RegExp(r'[/\\]')).last;
    final SongEntity song;
    try {
      if (!files.exists(path)) {
        await forget(path);
      }
      song = _formatOf(name).read(await files.read(path), fileName: name);
    } catch (e, s) {
      return Result.failure(SongLoadFailure(path, e, s));
    }
    final remembered = await _remember(
      RecentSongEntity(path: path, title: song.title, openedAt: DateTime.now()),
    );
    if (remembered.isFailure) {
      return Result.failure(remembered.failure);
    }
    return Result.success(song);
  }

  SongFormat _formatOf(String name) {
    final extension = name.contains('.')
        ? name.split('.').last.toLowerCase()
        : '';
    return formats.firstWhere(
      (f) => f.extensions.contains(extension),
      orElse: () => throw UnsupportedError('No song format reads .$extension'),
    );
  }

  @override
  Future<Result<SongEntity>> loadLevel(LevelEntity level) async {
    final SongEntity song;
    try {
      song = _formatOf(
        level.file,
      ).read(await levels.readFile(level.file), fileName: level.file);
    } catch (e, s) {
      return Result.failure(SongLoadFailure(level.title, e, s));
    }
    final left = await closed();
    if (left.isFailure) {
      return Result.failure(left.failure);
    }
    return Result.success(
      SongEntity(
        title: level.title,
        score: song.score,
        timing: song.timing,
        programs: song.programs,
      ),
    );
  }

  @override
  Future<Result<List<RecentSongEntity>>> recent() async {
    try {
      return Result.success(await _read());
    } catch (e, s) {
      return Result.failure(RecentSongsFailure(e, s));
    }
  }

  @override
  Future<Result<void>> forget(String path) async {
    try {
      await _write([
        for (final song in await _read())
          if (song.path != path) song,
      ]);
      return const Result.success();
    } catch (e, s) {
      return Result.failure(RecentSongsFailure(e, s));
    }
  }

  @override
  Future<Result<bool>> wasOpen() async {
    try {
      return Result.success(await recentSongs.readOpen() ?? true);
    } catch (e, s) {
      return Result.failure(RecentSongsFailure(e, s));
    }
  }

  @override
  Future<Result<void>> closed() async {
    try {
      await recentSongs.writeOpen(false);
      return const Result.success();
    } catch (e, s) {
      return Result.failure(RecentSongsFailure(e, s));
    }
  }

  Future<Result<void>> _remember(RecentSongEntity song) async {
    try {
      await recentSongs.writeOpen(true);
      await _write(
        [
          song,
          for (final other in await _read())
            if (other.path != song.path) other,
        ].take(recentLimit).toList(),
      );
      return const Result.success();
    } catch (e, s) {
      return Result.failure(RecentSongsFailure(e, s));
    }
  }

  Future<String?> _lastFolder() async {
    try {
      for (final song in await _read()) {
        if (files.folderExists(song.folder)) {
          return song.folder;
        }
      }
    } catch (_) {}
    return null;
  }

  Future<List<RecentSongEntity>> _read() async => [
    for (final json in await recentSongs.read()) RecentSongModel.fromJson(json),
  ];

  Future<void> _write(List<RecentSongEntity> songs) =>
      recentSongs.write([for (final s in songs) RecentSongModel.toJson(s)]);
}
