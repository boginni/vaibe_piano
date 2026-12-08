import '../instrument_view/instrument_view_enum.dart';
import 'screen_layout_enum.dart';
import 'sheet_width_enum.dart';
import '../song_view/song_view_enum.dart';

final class ScreenViewEntity {
  const ScreenViewEntity({
    this.layout = ScreenLayoutEnum.songAndInstrument,
    this.songView = SongViewEnum.sheet,
    this.instrumentView = InstrumentViewEnum.piano,
    this.sheetWidth = SheetWidthEnum.wide,
  });

  final ScreenLayoutEnum layout;
  final SongViewEnum songView;
  final InstrumentViewEnum instrumentView;
  final SheetWidthEnum sheetWidth;

  ScreenViewEntity copyWith({
    ScreenLayoutEnum? layout,
    SongViewEnum? songView,
    InstrumentViewEnum? instrumentView,
    SheetWidthEnum? sheetWidth,
  }) => ScreenViewEntity(
    layout: layout ?? this.layout,
    songView: songView ?? this.songView,
    instrumentView: instrumentView ?? this.instrumentView,
    sheetWidth: sheetWidth ?? this.sheetWidth,
  );

  @override
  bool operator ==(Object other) =>
      other is ScreenViewEntity &&
      other.layout == layout &&
      other.songView == songView &&
      other.instrumentView == instrumentView &&
      other.sheetWidth == sheetWidth;

  @override
  int get hashCode => Object.hash(layout, songView, instrumentView, sheetWidth);
}
