import 'package:flutter/material.dart';

import '../../blank_sheet/components/blank_sheet_component.dart';
import '../components/shell_status_component.dart';
import '../controllers/shell_controller.dart';

class ShellBlankSheetPage extends StatelessWidget {
  const ShellBlankSheetPage({
    super.key,
    required this.controller,
    required this.noteNames,
  });

  final ShellController controller;
  final List<String> noteNames;

  @override
  Widget build(BuildContext context) {
    final shell = controller.store;
    final sound = controller.soundController;
    final blankSheet = controller.blankSheetController;

    return BlankSheetComponent(
      store: blankSheet.store,
      cursor: blankSheet.cursor,
      scoreView: blankSheet.scoreView,
      status: ShellStatusComponent(
        noteNames: noteNames,
        soundStore: sound.store,
        heldNotesStore: controller.heldNotesStore,
      ),
      onAdvance: controller.freePlayController.advance,
      onClear: controller.freePlayController.clear,
      onExport: blankSheet.export,
      onPause: blankSheet.togglePause,
      onOpenExports: controller.localFilesController.store.canOpenFolders
          ? blankSheet.openExports
          : null,
      maxWidth: shell.view.sheetWidth.maxWidth,
    );
  }
}
