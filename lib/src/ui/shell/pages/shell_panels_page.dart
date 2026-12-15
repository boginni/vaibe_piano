import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../settings/controllers/settings_tab_enum.dart';
import '../components/shell_metronome_panel_component.dart';
import '../components/shell_sheet_panel_component.dart';
import '../components/shell_song_bar_component.dart';
import '../components/shell_view_panel_component.dart';
import '../controllers/shell_controller.dart';

class ShellPanelsPage extends StatelessWidget {
  const ShellPanelsPage({
    super.key,
    required this.controller,
    required this.onOpenLevels,
    required this.onOpenSettings,
  });

  final ShellController controller;
  final VoidCallback onOpenLevels;
  final void Function([SettingsTabEnum? tab]) onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shell = controller.store;
    final playAlong = controller.playAlongController;
    final metronome = controller.metronomeController;

    return Column(
      children: [
        ShellSongBarComponent(
          songStore: playAlong.store,
          shellStore: shell,
          metronomeStore: metronome.store,
          onOpenSong: () =>
              controller.songController.openSong(label: l10n.scores),
          onOpenLevels: onOpenLevels,
          onTogglePlaybackPanel:
              controller.layoutController.togglePlaybackPanel,
          onListen: controller.songController.toggleListening,
          onLoopStart: playAlong.runController.setLoopStart,
          onLoopEnd: playAlong.runController.setLoopEnd,
          onClearLoop: playAlong.runController.clearLoop,
          onExport: playAlong.exportLoop,
          onStartOver: controller.songController.startOver,
          onCloseSong: controller.songController.closeSong,
          onToggleViewPanel: controller.layoutController.toggleViewPanel,
          onToggleSheetPanel: controller.layoutController.toggleSheetPanel,
          onToggleMetronome: controller.layoutController.toggleMetronome,
          onOpenSettings: onOpenSettings,
          onTogglePracticePanel:
              controller.layoutController.togglePracticePanel,
        ),
        ShellViewPanelComponent(
          shellStore: shell,
          songStore: playAlong.store,
          onSongView: controller.layoutController.setSongView,
          onInstrumentView: controller.freePlayController.setInstrumentView,
          onLayout: controller.layoutController.setLayout,
          onFreePlayView: controller.freePlayController.setFreePlayView,
          onBlankSheetNotes: controller.freePlayController.setBlankSheetNotes,
          onBlankSheetDots: controller.freePlayController.setBlankSheetDots,
          onLaneLabel: controller.layoutController.setLaneLabel,
        ),
        ShellSheetPanelComponent(
          shellStore: shell,
          songStore: playAlong.store,
          sheetStore: playAlong.viewStore,
          onSheetWidth: controller.layoutController.setSheetWidth,
          onShowHands: playAlong.viewController.showHands,
          onNoteNames: playAlong.viewController.setNoteNames,
          onHorizontal: playAlong.viewController.setHorizontal,
          onFollow: playAlong.viewController.setFollow,
          onHideMuted: playAlong.viewController.setHideMuted,
          onTrace: playAlong.traceController.setTrace,
          onZoomIn: playAlong.viewController.zoomIn,
          onZoomOut: playAlong.viewController.zoomOut,
          onResetZoom: playAlong.viewController.resetZoom,
          onFingering: playAlong.viewController.setFingering,
          onFingeringExplanation:
              playAlong.viewController.setFingeringExplanation,
          onAskFingering: playAlong.fingeringController.askFingering,
          onPasteFingering: playAlong.fingeringController.pasteFingering,
          onRetryFingering: playAlong.fingeringController.copyFingeringRetry,
          onClearFingering: playAlong.fingeringController.clearFingering,
        ),
        ShellMetronomePanelComponent(
          shellStore: shell,
          metronomeStore: metronome.store,
          onRunningToggled: metronome.toggleRunning,
          onBpmChanged: metronome.setBpm,
          onVolumeChanged: metronome.setVolume,
          onSync: metronome.setSync,
          onClicksPerSongBeat: metronome.setClicksPerSongBeat,
          onCountIn: metronome.setCountIn,
          onOpenSettings: () => onOpenSettings(SettingsTabEnum.metronome),
        ),
      ],
    );
  }
}
