import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/fingering_paste_entity.dart';
import '../../domain/dto/entities/fingering_request_mode.dart';
import '../../domain/dto/entities/sheet_selection_entity.dart';
import '../../domain/dto/entities/song_entity.dart';
import '../../domain/failures/fingering_failure.dart';
import '../../domain/repositories/fingering_repository.dart';
import '../datasources/clipboard_datasource.dart';
import '../datasources/fingerings_datasource.dart';
import '../dto/models/fingering/fingering_answer_model.dart';
import '../dto/models/fingering/fingering_request_model.dart';
import '../dto/models/fingering/fingering_score_model.dart';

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
  Future<Result<void>> request(
    String path,
    SongEntity song,
    SheetSelectionEntity selection, {
    required bool right,
    required bool left,
    required FingeringRequestMode mode,
    required bool explain,
  }) async {
    try {
      final request = FingeringRequestModel.fromSong(
        path,
        song,
        selection,
        right: right,
        left: left,
        mode: mode,
        explain: explain,
      );
      await _ask(request);
      return const Result.success();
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
      final saved = await fingerings.readRequest();
      final request = saved == null
          ? null
          : FingeringRequestModel.fromJson(saved);
      if (request == null || request.path != path) {
        return Result.success(
          FingeringPasteEntity(
            song: song,
            asked: false,
            found: 0,
            notes: 0,
            failed: 0,
            canRetry: false,
          ),
        );
      }
      final answer = FingeringAnswerModel.check(
        await clipboard.read() ?? '',
        request,
      );
      final kept = {...await fingerings.read(path), ...answer.fingers};
      if (answer.fingers.isNotEmpty) {
        await fingerings.write(path, kept);
      }
      final canRetry =
          request.mode == FingeringRequestMode.normal &&
          answer.found > 0 &&
          answer.failed.isNotEmpty;
      await fingerings.writeRetry(
        canRetry ? request.retry(answer.failed).toJson() : null,
      );
      return Result.success(
        FingeringPasteEntity(
          song: _with(song, kept),
          asked: true,
          found: answer.found,
          notes: answer.notes,
          failed: answer.failed.length,
          canRetry: canRetry,
        ),
      );
    } catch (e, s) {
      return Result.failure(FingeringFailure(e, s));
    }
  }

  @override
  Future<Result<void>> retry() async {
    try {
      final saved = await fingerings.readRetry();
      if (saved != null) {
        await _ask(FingeringRequestModel.fromJson(saved));
        await fingerings.writeRetry(null);
      }
      return const Result.success();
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

  // Copies it, and remembers it as the request the next answer is for.
  Future<void> _ask(FingeringRequestModel request) async {
    await clipboard.copy(request.write());
    await fingerings.writeRequest(request.toJson());
  }

  static SongEntity _with(SongEntity song, Map<String, String> fingers) =>
      SongEntity(
        title: song.title,
        score: FingeringScoreModel.apply(song.score, fingers),
        timing: song.timing,
      );
}
