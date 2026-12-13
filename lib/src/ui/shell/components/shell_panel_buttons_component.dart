import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/shell_store.dart';

class ShellPanelButtonsComponent extends StatelessWidget {
  const ShellPanelButtonsComponent({
    super.key,
    required this.shellStore,
    required this.hasSong,
    required this.metronomeOn,
    required this.onToggleViewPanel,
    required this.onToggleSheetPanel,
    required this.onToggleMetronome,
    required this.onOpenSettings,
    required this.onTogglePracticePanel,
  });

  final ShellStore shellStore;
  final bool hasSong;
  final bool metronomeOn;
  final VoidCallback onToggleViewPanel;
  final VoidCallback onToggleSheetPanel;
  final VoidCallback onToggleMetronome;
  final VoidCallback onOpenSettings;
  final VoidCallback onTogglePracticePanel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: l10n.view,
          isSelected: shellStore.viewPanelOpen,
          onPressed: onToggleViewPanel,
          icon: const Icon(Icons.visibility_outlined),
          selectedIcon: const Icon(Icons.visibility),
        ),
        if (hasSong)
          IconButton(
            tooltip: l10n.sheet,
            isSelected: shellStore.sheetPanelOpen,
            onPressed: onToggleSheetPanel,
            icon: const Icon(Icons.article_outlined),
            selectedIcon: const Icon(Icons.article),
          ),
        IconButton(
          tooltip: l10n.metronome,
          isSelected: shellStore.metronomeOpen,
          onPressed: onToggleMetronome,
          icon: Badge(
            isLabelVisible: metronomeOn,
            smallSize: 8,
            child: const Icon(Icons.av_timer),
          ),
        ),
        IconButton(
          tooltip: l10n.settings,
          onPressed: onOpenSettings,
          icon: const Icon(Icons.settings_outlined),
        ),
        IconButton(
          tooltip: l10n.practice,
          isSelected: shellStore.practicePanelOpen,
          onPressed: onTogglePracticePanel,
          icon: const Icon(Icons.piano_outlined),
          selectedIcon: const Icon(Icons.piano),
        ),
      ],
    );
  }
}
