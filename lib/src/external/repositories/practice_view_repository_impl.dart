import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/instrument_view_enum.dart';
import '../../domain/dto/entities/practice_layout_enum.dart';
import '../../domain/dto/entities/song_view_enum.dart';
import '../../domain/dto/entities/practice_view_entity.dart';
import '../../domain/dto/entities/sheet_width_enum.dart';
import '../../domain/failures/practice_view_failure.dart';
import '../../domain/repositories/practice_view_repository.dart';
import '../datasources/practice_view_datasource.dart';

class PracticeViewRepositoryImpl implements PracticeViewRepository {
  const PracticeViewRepositoryImpl(this.datasource);

  final PracticeViewDatasource datasource;

  @override
  Future<Result<PracticeViewEntity>> load() async {
    try {
      final saved = await datasource.read();
      const defaults = PracticeViewEntity();
      return Result.success(
        PracticeViewEntity(
          // A value from another version of the app falls back to the default.
          layout:
              PracticeLayoutEnum.values.asNameMap()[saved['layout']] ??
              defaults.layout,
          songView:
              SongViewEnum.values.asNameMap()[saved['songView']] ??
              defaults.songView,
          instrumentView:
              InstrumentViewEnum.values.asNameMap()[saved['instrumentView']] ??
              defaults.instrumentView,
          sheetWidth:
              SheetWidthEnum.values.asNameMap()[saved['sheetWidth']] ??
              defaults.sheetWidth,
        ),
      );
    } catch (e, s) {
      return Result.failure(PracticeViewFailure(e, s));
    }
  }

  @override
  Future<Result<void>> save(PracticeViewEntity view) async {
    try {
      await datasource.write({
        'layout': view.layout.name,
        'songView': view.songView.name,
        'instrumentView': view.instrumentView.name,
        'sheetWidth': view.sheetWidth.name,
      });
      return const Result.success();
    } catch (e, s) {
      return Result.failure(PracticeViewFailure(e, s));
    }
  }
}
