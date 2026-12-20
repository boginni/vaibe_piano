import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/play_along/fingering_paste_entity.dart';
import '../../domain/dto/entities/play_along/fingering_request_mode_enum.dart';
import '../../domain/dto/entities/play_along/sheet_selection_entity.dart';
import '../../domain/dto/entities/play_along/song_entity.dart';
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
      return Result.success(
        FingeringScoreModel.applyToSong(song, await fingerings.read(path)),
      );
    } catch (e, s) {
      return Result.failure(FingeringFailure(e, s));
    }
  }

  @override
  Future<Result<void>> request(
    String path,
    SongEntity song,
    SheetSelectionEntity selection, {
    required bool isRightHand,
    required bool isLeftHand,
    required FingeringRequestModeEnum mode,
    required bool shouldExplain,
  }) async {
    try {
      final request = FingeringRequestModel.fromSong(
        path,
        song,
        selection,
        isRightHand: isRightHand,
        isLeftHand: isLeftHand,
        mode: mode,
        explain: shouldExplain,
      );

      await clipboard.copy(request.write());

      await fingerings.writeRequest(request.toJson());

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
      final savedRequest = await fingerings.readRequest();
      final request = savedRequest == null
          ? null
          : FingeringRequestModel.fromJson(savedRequest);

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

      final keptFingers = {...await fingerings.read(path), ...answer.fingers};

      if (answer.fingers.isNotEmpty) {
        await fingerings.write(path, keptFingers);
      }

      final canRetry =
          !request.isRetry && answer.found > 0 && answer.failed.isNotEmpty;

      await fingerings.writeRetry(
        canRetry ? request.retry(answer.failed).toJson() : null,
      );

      return Result.success(
        FingeringPasteEntity(
          song: FingeringScoreModel.applyToSong(song, keptFingers),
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
      final savedRetry = await fingerings.readRetry();

      if (savedRetry != null) {
        final request = FingeringRequestModel.fromJson(savedRetry);

        await clipboard.copy(request.write());

        await fingerings.writeRequest(request.toJson());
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
      return Result.success(FingeringScoreModel.applyToSong(song, const {}));
    } catch (e, s) {
      return Result.failure(FingeringFailure(e, s));
    }
  }
}
