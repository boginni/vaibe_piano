import 'instrument_view_enum.dart';
import 'practice_layout_enum.dart';
import 'sheet_width_enum.dart';
import 'song_view_enum.dart';

// How the practice screen is set out, kept between runs.
final class PracticeViewEntity {
  const PracticeViewEntity({
    this.layout = PracticeLayoutEnum.songAndInstrument,
    this.songView = SongViewEnum.sheet,
    this.instrumentView = InstrumentViewEnum.piano,
    this.sheetWidth = SheetWidthEnum.wide,
  });

  final PracticeLayoutEnum layout;
  final SongViewEnum songView;
  final InstrumentViewEnum instrumentView;
  final SheetWidthEnum sheetWidth;

  PracticeViewEntity copyWith({
    PracticeLayoutEnum? layout,
    SongViewEnum? songView,
    InstrumentViewEnum? instrumentView,
    SheetWidthEnum? sheetWidth,
  }) => PracticeViewEntity(
    layout: layout ?? this.layout,
    songView: songView ?? this.songView,
    instrumentView: instrumentView ?? this.instrumentView,
    sheetWidth: sheetWidth ?? this.sheetWidth,
  );

  @override
  bool operator ==(Object other) =>
      other is PracticeViewEntity &&
      other.layout == layout &&
      other.songView == songView &&
      other.instrumentView == instrumentView &&
      other.sheetWidth == sheetWidth;

  @override
  int get hashCode => Object.hash(layout, songView, instrumentView, sheetWidth);
}
