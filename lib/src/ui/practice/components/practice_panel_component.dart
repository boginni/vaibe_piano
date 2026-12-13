import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../shell/components/shell_side_panel_component.dart';

class PracticePanelComponent extends StatelessWidget {
  const PracticePanelComponent({
    super.key,
    required this.open,
    required this.onClose,
    required this.song,
  });

  final bool open;
  final VoidCallback onClose;
  final Widget song;

  @override
  Widget build(BuildContext context) {
    return ShellSidePanelComponent(
      open: open,
      left: false,
      title: context.l10n.practice,
      closeTooltip: context.l10n.close_the_practice_panel,
      onClose: onClose,
      children: [song],
    );
  }
}
