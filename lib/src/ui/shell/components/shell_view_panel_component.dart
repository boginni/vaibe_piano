import 'package:flutter/material.dart';

import '../../../domain/dto/entities/instrument_view/instrument_view_enum.dart';
import '../../../domain/dto/entities/shell/free_play_view_enum.dart';
import '../../../domain/dto/entities/shell/screen_layout_enum.dart';
import '../../../domain/dto/entities/song_view/lane_label_enum.dart';
import '../../../domain/dto/entities/song_view/song_view_enum.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../controllers/shell_store.dart';
import 'shell_drop_panel_component.dart';
import 'shell_free_play_picker_component.dart';
import 'shell_lane_label_picker_component.dart';
import 'shell_layout_picker_component.dart';
import 'shell_views_component.dart';

class ShellViewPanelComponent extends StatelessWidget {
  const ShellViewPanelComponent({
    super.key,
    required this.shellStore,
    required this.songStore,
    required this.onSongView,
    required this.onInstrumentView,
    required this.onLayout,
    required this.onFreePlayView,
    required this.onBlankSheetNotes,
    required this.onBlankSheetDots,
    required this.onLaneLabel,
  });

  final ShellStore shellStore;
  final PlayAlongStore songStore;
  final ValueChanged<SongViewEnum> onSongView;
  final ValueChanged<InstrumentViewEnum> onInstrumentView;
  final ValueChanged<ScreenLayoutEnum> onLayout;
  final ValueChanged<FreePlayViewEnum> onFreePlayView;
  final ValueChanged<bool> onBlankSheetNotes;
  final ValueChanged<bool> onBlankSheetDots;
  final ValueChanged<LaneLabelEnum> onLaneLabel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([shellStore, songStore]),
      builder: (context, child) {
        final view = shellStore.view;
        final hasSong = songStore.state is PlayAlongStoreSuccessState;

        return ShellDropPanelComponent(
          open: shellStore.viewPanelOpen,
          children: [
            ShellViewsComponent(
              songView: view.songView,
              instrumentView: view.instrumentView,
              onSongView: onSongView,
              onInstrumentView: onInstrumentView,
              hasSong: hasSong,
            ),
            if (hasSong == false)
              ShellFreePlayPickerComponent(
                view: view.freePlayView,
                notes: view.blankSheetNotes,
                dots: view.blankSheetDots,
                onView: onFreePlayView,
                onNotes: onBlankSheetNotes,
                onDots: onBlankSheetDots,
              ),
            ShellLaneLabelPickerComponent(
              label: view.laneLabel,
              onSelect: onLaneLabel,
            ),
            ShellLayoutPickerComponent(
              layout: view.layout,
              onSelect: onLayout,
              hasSong: hasSong,
            ),
          ],
        );
      },
    );
  }
}
