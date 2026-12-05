import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/piano_view_store.dart';

class PianoPanelButtonsComponent extends StatelessWidget {
  const PianoPanelButtonsComponent({
    super.key,
    required this.panel,
    required this.metronomeRunning,
    required this.onToggle,
  });

  final PianoPanel? panel;

  // Shown on its button, so a running metronome is seen with its panel shut.
  final bool metronomeRunning;
  final ValueChanged<PianoPanel> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: l10n.metronome,
          isSelected: panel == PianoPanel.metronome,
          onPressed: () => onToggle(PianoPanel.metronome),
          icon: Badge(
            isLabelVisible: metronomeRunning,
            smallSize: 8,
            child: const Icon(Icons.av_timer),
          ),
        ),
        IconButton(
          tooltip: l10n.sound_controls,
          isSelected: panel == PianoPanel.controls,
          onPressed: () => onToggle(PianoPanel.controls),
          icon: const Icon(Icons.tune),
        ),
      ],
    );
  }
}
