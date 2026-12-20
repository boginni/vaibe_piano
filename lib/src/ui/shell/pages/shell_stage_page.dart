import 'package:flutter/material.dart';

import '../../play_along/components/play_along_session_controls_component.dart';
import '../components/shell_instrument_view_component.dart';
import '../components/shell_note_effects_component.dart';
import '../components/shell_layout_component.dart';
import '../../song_view/components/song_view_component.dart';
import '../components/shell_status_component.dart';
import '../controllers/shell_controller.dart';
import 'shell_blank_sheet_page.dart';

class ShellStagePage extends StatelessWidget {
  const ShellStagePage({
    super.key,
    required this.controller,
    required this.noteNames,
  });

  final ShellController controller;
  final List<String> noteNames;

  @override
  Widget build(BuildContext context) {
    final shell = controller.store;
    final playAlong = controller.playAlongController;
    final sound = controller.soundController;
    final microphone = controller.microphoneInputController;

    return ListenableBuilder(
      listenable: Listenable.merge([
        shell,
        controller.pianoStore,
        playAlong.viewStore,
        controller.localFilesController.store,
      ]),
      builder: (context, child) {
        return ShellLayoutComponent(
          layout: shell.view.layout,
          sideways: shell.view.instrumentView.strings != null,
          song: SongViewComponent(
            noteNames: noteNames,
            songStore: playAlong.store,
            view: shell.view,
            status: ShellStatusComponent(
              noteNames: noteNames,
              soundStore: sound.store,
              heldNotesStore: controller.heldNotesStore,
            ),
            trail: controller.noteTrailStore,
            cursor: playAlong.cursor,
            microphoneStore: microphone.store,
            tunerStore: microphone.tunerStore,
            scoreView: playAlong.viewController.scoreView,
            traces: playAlong.traceController.traces.sheet,
            onSeek: playAlong.runController.seek,
            onAdvance: controller.songController.advance,
            onCloseSong: controller.songController.closeSong,
            pianoSpan: controller.pianoStore.spanAt,
            hiddenParts: playAlong.viewStore.state.hiddenOnSheet,
            songControls: PlayAlongSessionControlsComponent(
              store: playAlong.session,
              onPause: controller.songController.togglePause,
              onExport: playAlong.sessionController.exportSession,
              onOpenExports:
                  controller.localFilesController.store.canOpenFolders
                  ? playAlong.sessionController.openExports
                  : null,
              onClear: playAlong.sessionController.clear,
            ),
            blankSheet: ShellBlankSheetPage(
              controller: controller,
              noteNames: noteNames,
            ),
          ),
          status: ShellStatusComponent(
            noteNames: noteNames,
            soundStore: sound.store,
            heldNotesStore: controller.heldNotesStore,
          ),
          instrument: ShellNoteEffectsComponent(
            store: controller.noteEffectsController.store,
            songStore: playAlong.store,
            violinStore: controller.violinStore,
            view: shell.view.instrumentView,
            pianoSpan: controller.pianoStore.spanAt,
            child: ShellInstrumentViewComponent(
              noteNames: noteNames,
              view: shell.view.instrumentView,
              pianoStore: controller.pianoStore,
              violinStore: controller.violinStore,
              heldNotesStore: controller.heldNotesStore,
              songStore: playAlong.store,
              sheetStore: playAlong.viewStore,
              onNoteDown: controller.pressKey,
              onNoteUp: controller.releaseKey,
              onMoveSpan: controller.songController.pianoController.moveSpan,
              onShowSpanAround:
                  controller.songController.pianoController.showSpanAround,
            ),
          ),
        );
      },
    );
  }
}
