import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/instrument_view/instrument_view_enum.dart';
import '../../domain/dto/entities/shell/free_play_view_enum.dart';
import '../../domain/dto/entities/shell/screen_layout_enum.dart';
import '../../domain/dto/entities/song_view/lane_label_enum.dart';
import '../../domain/dto/entities/song_view/song_view_enum.dart';
import '../../domain/dto/entities/shell/screen_view_entity.dart';
import '../../domain/dto/entities/shell/sheet_width_enum.dart';
import '../../domain/failures/screen_view_failure.dart';
import '../../domain/repositories/screen_view_repository.dart';
import '../datasources/screen_view_datasource.dart';

class ScreenViewRepositoryImpl implements ScreenViewRepository {
  const ScreenViewRepositoryImpl(this.datasource);

  final ScreenViewDatasource datasource;

  @override
  Future<Result<ScreenViewEntity>> load() async {
    try {
      final savedView = await datasource.read();
      const defaults = ScreenViewEntity();

      return Result.success(
        ScreenViewEntity(
          layout:
              ScreenLayoutEnum.values.asNameMap()[savedView['layout']] ??
              defaults.layout,
          songView:
              SongViewEnum.values.asNameMap()[savedView['songView']] ??
              defaults.songView,
          instrumentView:
              InstrumentViewEnum.values
                  .asNameMap()[savedView['instrumentView']] ??
              defaults.instrumentView,
          sheetWidth:
              SheetWidthEnum.values.asNameMap()[savedView['sheetWidth']] ??
              defaults.sheetWidth,
          practicePanelOpen:
              savedView['practicePanelOpen'] as bool? ??
              defaults.practicePanelOpen,
          freePlayView:
              FreePlayViewEnum.values.asNameMap()[savedView['freePlayView']] ??
              defaults.freePlayView,
          blankSheetNotes:
              savedView['blankSheetNotes'] as bool? ?? defaults.blankSheetNotes,
          blankSheetDots:
              savedView['blankSheetDots'] as bool? ?? defaults.blankSheetDots,
          laneLabel:
              LaneLabelEnum.values.asNameMap()[savedView['laneLabel']] ??
              defaults.laneLabel,
        ),
      );
    } catch (e, s) {
      return Result.failure(ScreenViewFailure(e, s));
    }
  }

  @override
  Future<Result<void>> save(ScreenViewEntity view) async {
    try {
      await datasource.write({
        'layout': view.layout.name,
        'songView': view.songView.name,
        'instrumentView': view.instrumentView.name,
        'sheetWidth': view.sheetWidth.name,
        'practicePanelOpen': view.practicePanelOpen,
        'freePlayView': view.freePlayView.name,
        'blankSheetNotes': view.blankSheetNotes,
        'blankSheetDots': view.blankSheetDots,
        'laneLabel': view.laneLabel.name,
      });

      return const Result.success();
    } catch (e, s) {
      return Result.failure(ScreenViewFailure(e, s));
    }
  }
}
