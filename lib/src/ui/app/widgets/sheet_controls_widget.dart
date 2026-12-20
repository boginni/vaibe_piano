import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import 'sheet_note_widget.dart';

class SheetControlsWidget extends StatelessWidget {
  const SheetControlsWidget({
    super.key,
    required this.paused,
    required this.played,
    required this.onPause,
    required this.onExport,
    required this.onOpenExports,
    required this.onClear,
    required this.clearTooltip,
    this.note,
    this.failed = false,
  });

  static const clearance = 72.0;

  final bool paused;

  final bool played;
  final VoidCallback onPause;
  final VoidCallback onExport;

  final VoidCallback? onOpenExports;
  final VoidCallback onClear;
  final String clearTooltip;
  final String? note;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final note = this.note;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            IconButton.filledTonal(
              onPressed: onPause,
              isSelected: paused,
              icon: const Icon(Icons.pause),
              selectedIcon: const Icon(Icons.play_arrow),
              tooltip: paused ? l10n.go_on : l10n.pause,
            ),
            IconButton.filledTonal(
              onPressed: played ? onExport : null,
              icon: const Icon(Icons.file_download_outlined),
              tooltip: l10n.export_what_was_played,
            ),
            IconButton.filledTonal(
              onPressed: onOpenExports,
              icon: const Icon(Icons.folder_open_outlined),
              tooltip: l10n.open_the_exports_folder,
            ),
            IconButton.filledTonal(
              onPressed: played ? onClear : null,
              icon: const Icon(Icons.restart_alt),
              tooltip: clearTooltip,
            ),
          ],
        ),
        if (paused) SheetNoteWidget(l10n.paused),
        if (note != null) SheetNoteWidget(note, failed: failed),
      ],
    );
  }
}
