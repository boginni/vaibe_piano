import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/fingering_paste_entity.dart';
import '../../domain/dto/entities/song_entity.dart';
import '../../domain/failures/fingering_failure.dart';
import '../../domain/repositories/fingering_repository.dart';
import '../datasources/clipboard_datasource.dart';
import '../datasources/fingerings_datasource.dart';
import '../dto/models/fingering/fingering_score_model.dart';
import '../dto/models/fingering/fingering_text_model.dart';

class FingeringRepositoryImpl implements FingeringRepository {
  const FingeringRepositoryImpl(this.fingerings, this.clipboard);

  final FingeringsDatasource fingerings;
  final ClipboardDatasource clipboard;

  @override
  Future<Result<SongEntity>> apply(String path, SongEntity song) async {
    try {
      return Result.success(_with(song, await fingerings.read(path)));
    } catch (e, s) {
      return Result.failure(FingeringFailure(e, s));
    }
  }

  @override
  Future<Result<FingeringPasteEntity>> paste(
    String path,
    SongEntity song,
  ) async {
    try {
      final pasted = FingeringTextModel.parse(
        await clipboard.read() ?? '',
        song.score,
      );
      final kept = {...await fingerings.read(path), ...pasted.fingers};
      if (pasted.fingers.isNotEmpty) {
        await fingerings.write(path, kept);
      }
      return Result.success(
        FingeringPasteEntity(
          song: _with(song, kept),
          notes: pasted.notes,
          unmatched: pasted.unmatched,
        ),
      );
    } catch (e, s) {
      return Result.failure(FingeringFailure(e, s));
    }
  }

  @override
  Future<Result<SongEntity>> clear(String path, SongEntity song) async {
    try {
      await fingerings.write(path, const {});
      return Result.success(_with(song, const {}));
    } catch (e, s) {
      return Result.failure(FingeringFailure(e, s));
    }
  }

  static SongEntity _with(SongEntity song, Map<String, String> fingers) =>
      SongEntity(
        title: song.title,
        score: FingeringScoreModel.apply(song.score, fingers),
        timing: song.timing,
      );
}
