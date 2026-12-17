import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/levels/level_entity.dart';
import '../../domain/dto/entities/play_along/recent_song_entity.dart';
import '../../domain/dto/entities/play_along/song_entity.dart';
import '../../domain/failures/song_failure.dart';
import '../../domain/repositories/song_repository.dart';
import '../datasources/levels_datasource.dart';
import '../datasources/recent_songs_datasource.dart';
import '../datasources/song_file_datasource.dart';
import '../dto/models/song_path_model.dart';
import '../dto/models/recent_song_model.dart';
import '../dto/models/song_formats/song_format.dart';

class SongRepositoryImpl implements SongRepository {
  const SongRepositoryImpl(
    this.files,
    this.recentSongs,
    this.levels,
    this.formats, {
    this.recentLimit = 10,
  });

  final SongFileDatasource files;
  final RecentSongsDatasource recentSongs;
  final LevelsDatasource levels;

  final List<SongFormat> formats;

  final int recentLimit;

  @override
  Future<Result<String?>> pick({required String label}) async {
    final recentResult = await recent();
    final lastFolder = recentResult.isFailure
        ? null
        : recentResult.success
              .map((song) => song.folder)
              .where(files.folderExists)
              .firstOrNull;

    try {
      return Result.success(
        await files.pick(
          label: label,
          extensions: [for (final format in formats) ...format.extensions],
          initialDirectory: lastFolder,
        ),
      );
    } catch (e, s) {
      return Result.failure(SongPickFailure(e, s));
    }
  }

  @override
  Future<Result<SongEntity>> load(String path) async {
    final name = SongPathModel(path).fileName;
    final SongEntity song;

    if (files.exists(path) == false) {
      final forgetResult = await forget(path);

      if (forgetResult.isFailure) {
        return Result.failure(forgetResult.failure);
      }
    }

    try {
      song = SongFormat.ofFile(
        name,
        formats,
      ).read(await files.read(path), fileName: name);
    } catch (e, s) {
      return Result.failure(SongLoadFailure(path, e, s));
    }

    if (SongPathModel(path).canReopen == false) {
      return Result.success(song);
    }

    try {
      await recentSongs.writeOpen(true);

      final openedSong = RecentSongEntity(
        path: path,
        title: song.title,
        openedAt: DateTime.now(),
      );

      final otherSongs = RecentSongModel.listFromJson(await recentSongs.read())
          .where((recentSong) => recentSong.path != path);

      await recentSongs.write(
        RecentSongModel.listToJson(
          [openedSong, ...otherSongs].take(recentLimit).toList(),
        ),
      );
    } catch (e, s) {
      return Result.failure(RecentSongsFailure(e, s));
    }

    return Result.success(song);
  }

  @override
  Future<Result<SongEntity>> loadLevel(LevelEntity level) async {
    final SongEntity song;

    try {
      final format = SongFormat.ofFile(level.file, formats);

      song = format.read(
        await levels.readFile(level.file),
        fileName: level.file,
      );
    } catch (e, s) {
      return Result.failure(SongLoadFailure(level.title, e, s));
    }

    final closeResult = await closed();

    if (closeResult.isFailure) {
      return Result.failure(closeResult.failure);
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
      return Result.success(
        RecentSongModel.listFromJson(await recentSongs.read()),
      );
    } catch (e, s) {
      return Result.failure(RecentSongsFailure(e, s));
    }
  }

  @override
  Future<Result<void>> forget(String path) async {
    try {
      final otherSongs = RecentSongModel.listFromJson(await recentSongs.read())
          .where((song) => song.path != path);

      await recentSongs.write(RecentSongModel.listToJson(otherSongs.toList()));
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
}
