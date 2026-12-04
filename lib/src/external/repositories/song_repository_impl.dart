import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/song_entity.dart';
import '../../domain/failures/song_failure.dart';
import '../../domain/repositories/song_repository.dart';
import '../datasources/song_file_datasource.dart';
import '../dto/models/song_formats/song_format.dart';

class SongRepositoryImpl implements SongRepository {
  const SongRepositoryImpl(this.files, this.formats);

  final SongFileDatasource files;

  // Tried in order: the first that takes a file's extension reads it.
  final List<SongFormat> formats;

  @override
  Future<Result<String?>> pick({required String label}) async {
    try {
      return Result.success(
        await files.pick(
          label: label,
          extensions: [for (final f in formats) ...f.extensions],
        ),
      );
    } catch (e, s) {
      return Result.failure(SongPickFailure(e, s));
    }
  }

  @override
  Future<Result<SongEntity>> load(String path) async {
    final name = path.split('/').last;
    final extension = name.contains('.')
        ? name.split('.').last.toLowerCase()
        : '';
    try {
      final format = formats.firstWhere(
        (f) => f.extensions.contains(extension),
        orElse: () =>
            throw UnsupportedError('No song format reads .$extension'),
      );
      return Result.success(
        format.read(await files.read(path), fileName: name),
      );
    } catch (e, s) {
      return Result.failure(SongLoadFailure(path, e, s));
    }
  }
}
