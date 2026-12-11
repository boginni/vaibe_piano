import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:sheet_music/sheet_music.dart';

import '../../app/extensions/context_extensions.dart';
import '../controllers/blank_sheet_cursor_store.dart';
import '../controllers/blank_sheet_store.dart';
import 'blank_sheet_clock_component.dart';
import 'blank_sheet_note_component.dart';

class BlankSheetComponent extends StatelessWidget {
  const BlankSheetComponent({
    super.key,
    required this.store,
    required this.cursor,
    required this.scoreView,
    required this.status,
    required this.onAdvance,
    required this.onClear,
    required this.onExport,
    this.maxWidth = double.infinity,
  });

  final BlankSheetStore store;
  final BlankSheetCursorStore cursor;
  final ScoreViewController scoreView;

  // Shown over the sheet until something is played on it.
  final Widget status;
  final ValueChanged<Duration> onAdvance;
  final VoidCallback onClear;

  // Saves what was played to a file, once the sheet stops.
  final VoidCallback onExport;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final sheet = ColoredBox(
      color: sheetPaper,
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: ScoreView(
              controller: scoreView,
              playhead: cursor,
              colors: ScoreColors.of(
                context.colorScheme,
                [?store.score?.staves.first.part],
                fontFamily: context.textTheme.bodyMedium?.fontFamily,
              ),
              onSeek: (_) {},
              allHiddenText: '',
              traces: store.traces,
            ),
          ),
        ),
      ),
    );
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) => BlankSheetClockComponent(
        running: store.running,
        onAdvance: onAdvance,
        child: Stack(
          fit: StackFit.expand,
          children: [
            child!,
            if (!store.started)
              Center(child: status)
            else
              Positioned(
                top: 8,
                right: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        if (!store.running)
                          IconButton.filledTonal(
                            onPressed: onExport,
                            icon: const Icon(Icons.file_download_outlined),
                            tooltip: context.l10n.export_what_was_played,
                          ),
                        IconButton.filledTonal(
                          onPressed: onClear,
                          icon: const Icon(Icons.restart_alt),
                          tooltip: context.l10n.clear_the_sheet,
                        ),
                      ],
                    ),
                    if (store.failure != null)
                      BlankSheetNoteComponent(
                        context.l10n.could_not_export_what_was_played,
                      )
                    else if (store.exported case final path?)
                      BlankSheetNoteComponent(context.l10n.saved_to_x(path)),
                  ],
                ),
              ),
          ],
        ),
      ),
      child: sheet,
    );
  }
}
