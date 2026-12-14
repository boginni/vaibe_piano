import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../practice/components/practice_panel_component.dart';
import '../../practice/components/practice_pick_component.dart';
import '../../practice/components/practice_song_component.dart';
import '../../practice/components/practice_your_parts_component.dart';
import '../controllers/shell_controller.dart';

class ShellPracticePage extends StatelessWidget {
  const ShellPracticePage({
    super.key,
    required this.controller,
    required this.onOpenLevels,
  });

  final ShellController controller;
  final VoidCallback onOpenLevels;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shell = controller.store;
    final playAlong = controller.playAlongController;
    final sound = controller.soundController;

    return ListenableBuilder(
      listenable: shell,
      builder: (context, child) {
        return PracticePanelComponent(
          open: shell.practicePanelOpen,
          onClose: controller.layoutController.togglePracticePanel,
          song: PracticeSongComponent(
            songStore: playAlong.store,
            sheetStore: playAlong.viewStore,
            scoringStore: controller.scoringController.store,
            parts: PracticeYourPartsComponent(
              songStore: playAlong.store,
              sheetStore: playAlong.viewStore,
              soundStore: sound.store,
              onTogglePart: controller.practiceController.togglePart,
              onHands: playAlong.runController.setHands,
            ),
            pick: PracticePickComponent(
              songStore: playAlong.store,
              onOpenSong: () =>
                  controller.songController.openSong(label: l10n.scores),
              onOpenLevels: onOpenLevels,
            ),
            onAccompaniment: playAlong.viewController.setAccompaniment,
            onRestartOnMistakes: playAlong.runController.setRestartOnMistakes,
            onMode: playAlong.runController.setPracticeMode,
            onSaveResult: controller.songController.saveResult,
            onDeleteAttempt: controller.songController.deleteAttempt,
          ),
        );
      },
    );
  }
}
