import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../shell/components/shell_side_panel_component.dart';

class PracticePanelComponent extends StatelessWidget {
  const PracticePanelComponent({
    super.key,
    required this.open,
    required this.onClose,
    required this.input,
    required this.sound,
    required this.parts,
  });

  final bool open;
  final VoidCallback onClose;
  final Widget input;
  final Widget sound;
  final Widget parts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ShellSidePanelComponent(
      open: open,
      left: false,
      title: l10n.practice,
      closeTooltip: l10n.close_the_practice_panel,
      onClose: onClose,
      children: [input, const Divider(), sound, parts],
    );
  }
}
