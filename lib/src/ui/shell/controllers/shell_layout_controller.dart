import 'dart:async';

import '../../../domain/dto/entities/song_view/lane_label_enum.dart';
import '../../../domain/dto/entities/shell/screen_layout_enum.dart';
import '../../../domain/dto/entities/shell/screen_view_entity.dart';
import '../../../domain/dto/entities/song_view/song_view_enum.dart';
import '../../../domain/repositories/screen_view_repository.dart';
import '../../../domain/dto/entities/shell/sheet_width_enum.dart';
import '../../settings/controllers/settings_controller.dart';
import 'shell_store.dart';

class ShellLayoutController {
  const ShellLayoutController(
    this.viewRepository, {
    required this.store,
    required this.settingsController,
  });

  final ScreenViewRepository viewRepository;
  final ShellStore store;
  final SettingsController settingsController;

  Future<void> load() async {
    final result = await viewRepository.load();

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.view = result.success;
  }

  Future<void> setView(ScreenViewEntity view) async {
    store.view = view;
    final result = await viewRepository.save(view);

    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  Future<void> setLayout(ScreenLayoutEnum layout) =>
      setView(store.view.copyWith(layout: layout));

  Future<void> setSongView(SongViewEnum songView) =>
      setView(store.view.copyWith(songView: songView));

  Future<void> setSheetWidth(SheetWidthEnum sheetWidth) =>
      setView(store.view.copyWith(sheetWidth: sheetWidth));

  Future<void> setLaneLabel(LaneLabelEnum label) =>
      setView(store.view.copyWith(laneLabel: label));

  void toggleMetronome() {
    final open = !store.metronomeOpen;

    _shutOthers(opening: open);
    store.metronomeOpen = open;
  }

  void toggleViewPanel() {
    final open = !store.viewPanelOpen;

    _shutOthers(opening: open);
    store.viewPanelOpen = open;
  }

  void toggleSheetPanel() {
    final open = !store.sheetPanelOpen;

    _shutOthers(opening: open);
    store.sheetPanelOpen = open;
  }

  Future<void> togglePracticePanel() => setView(
    store.view.copyWith(practicePanelOpen: !store.view.practicePanelOpen),
  );

  /// Both side panels, as a tap beside them does where they cover the song.
  Future<void> closeSidePanels() async {
    store.playbackPanelOpen = false;

    if (store.view.practicePanelOpen) {
      await setView(store.view.copyWith(practicePanelOpen: false));
    }
  }

  void togglePlaybackPanel() =>
      store.playbackPanelOpen = !store.playbackPanelOpen;

  void _shutOthers({required bool opening}) {
    if (opening && settingsController.settings.onePanel) {
      store
        ..metronomeOpen = false
        ..viewPanelOpen = false
        ..sheetPanelOpen = false;
    }
  }

  /// With several open, the first in the bar stays.
  Future<void> setOnePanel(bool on) async {
    if (on) {
      store
        ..sheetPanelOpen = store.sheetPanelOpen && !store.viewPanelOpen
        ..metronomeOpen =
            store.metronomeOpen &&
            !store.viewPanelOpen &&
            !store.sheetPanelOpen;
    }

    await settingsController.setOnePanel(on);
  }
}
