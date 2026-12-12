import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../shell/components/shell_side_panel_component.dart';
import '../controllers/practice_tab_enum.dart';

class PracticePanelComponent extends StatelessWidget {
  const PracticePanelComponent({
    super.key,
    required this.open,
    required this.tab,
    required this.onTab,
    required this.onClose,
    required this.practice,
    required this.input,
    required this.sound,
  });

  final bool open;
  final PracticeTabEnum tab;
  final ValueChanged<PracticeTabEnum> onTab;
  final VoidCallback onClose;
  final Widget practice;
  final Widget input;
  final Widget sound;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ShellSidePanelComponent(
      open: open,
      left: false,
      title: l10n.practice,
      closeTooltip: l10n.close_the_practice_panel,
      onClose: onClose,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: SegmentedButton<PracticeTabEnum>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: PracticeTabEnum.practice,
                icon: const Icon(Icons.school_outlined),
                label: Text(l10n.song),
              ),
              ButtonSegment(
                value: PracticeTabEnum.input,
                icon: const Icon(Icons.input),
                label: Text(l10n.input),
              ),
              ButtonSegment(
                value: PracticeTabEnum.sound,
                icon: const Icon(Icons.volume_up_outlined),
                label: Text(l10n.sound),
              ),
            ],
            selected: {tab},
            onSelectionChanged: (s) => onTab(s.first),
          ),
        ),
        switch (tab) {
          PracticeTabEnum.practice => practice,
          PracticeTabEnum.input => input,
          PracticeTabEnum.sound => sound,
        },
      ],
    );
  }
}
