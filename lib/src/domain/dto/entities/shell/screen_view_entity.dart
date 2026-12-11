import '../instrument_view/instrument_view_enum.dart';
import 'free_play_view_enum.dart';
import 'screen_layout_enum.dart';
import 'sheet_width_enum.dart';
import '../song_view/lane_label_enum.dart';
import '../song_view/song_view_enum.dart';

final class ScreenViewEntity {
  const ScreenViewEntity({
    this.layout = ScreenLayoutEnum.songAndInstrument,
    this.songView = SongViewEnum.sheet,
    this.instrumentView = InstrumentViewEnum.piano,
    this.sheetWidth = SheetWidthEnum.wide,
    this.practicePanelOpen = false,
    this.freePlayView = FreePlayViewEnum.rising,
    this.blankSheetNotes = true,
    this.blankSheetDots = true,
    this.laneLabel = LaneLabelEnum.finger,
  });

  final ScreenLayoutEnum layout;
  final SongViewEnum songView;
  final InstrumentViewEnum instrumentView;
  final SheetWidthEnum sheetWidth;
  final bool practicePanelOpen;

  // Without a song: the notes rising, or written on a blank sheet, as notes,
  // dots or both.
  final FreePlayViewEnum freePlayView;
  final bool blankSheetNotes;
  final bool blankSheetDots;
  final LaneLabelEnum laneLabel;

  ScreenViewEntity copyWith({
    ScreenLayoutEnum? layout,
    SongViewEnum? songView,
    InstrumentViewEnum? instrumentView,
    SheetWidthEnum? sheetWidth,
    bool? practicePanelOpen,
    FreePlayViewEnum? freePlayView,
    bool? blankSheetNotes,
    bool? blankSheetDots,
    LaneLabelEnum? laneLabel,
  }) => ScreenViewEntity(
    layout: layout ?? this.layout,
    songView: songView ?? this.songView,
    instrumentView: instrumentView ?? this.instrumentView,
    sheetWidth: sheetWidth ?? this.sheetWidth,
    practicePanelOpen: practicePanelOpen ?? this.practicePanelOpen,
    freePlayView: freePlayView ?? this.freePlayView,
    blankSheetNotes: blankSheetNotes ?? this.blankSheetNotes,
    blankSheetDots: blankSheetDots ?? this.blankSheetDots,
    laneLabel: laneLabel ?? this.laneLabel,
  );

  @override
  bool operator ==(Object other) =>
      other is ScreenViewEntity &&
      other.layout == layout &&
      other.songView == songView &&
      other.instrumentView == instrumentView &&
      other.sheetWidth == sheetWidth &&
      other.practicePanelOpen == practicePanelOpen &&
      other.freePlayView == freePlayView &&
      other.blankSheetNotes == blankSheetNotes &&
      other.blankSheetDots == blankSheetDots &&
      other.laneLabel == laneLabel;

  @override
  int get hashCode => Object.hash(
    layout,
    songView,
    instrumentView,
    sheetWidth,
    practicePanelOpen,
    freePlayView,
    blankSheetNotes,
    blankSheetDots,
    laneLabel,
  );
}
