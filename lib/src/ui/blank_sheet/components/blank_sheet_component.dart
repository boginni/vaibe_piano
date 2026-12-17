import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:sheet_music/sheet_music.dart';

import '../../app/extensions/context_extensions.dart';
import '../../app/widgets/sheet_controls_widget.dart';
import '../controllers/blank_sheet_cursor_store.dart';
import '../controllers/blank_sheet_store.dart';
import 'blank_sheet_clock_component.dart';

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
    required this.onPause,
    required this.onOpenExports,
    this.maxWidth = double.infinity,
  });

  final BlankSheetStore store;
  final BlankSheetCursorStore cursor;
  final ScoreViewController scoreView;

  /// Shown over the sheet until something is played on it.
  final Widget status;
  final ValueChanged<Duration> onAdvance;
  final VoidCallback onClear;

  final VoidCallback onExport;

  final VoidCallback onPause;

  final VoidCallback? onOpenExports;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final colors = ScoreColors.of(
      context.colorScheme,
      [?store.score?.staves.first.part],
      fontFamily: context.textTheme.bodyMedium?.fontFamily,
      followTheme: true,
    );
    final sheet = ColoredBox(
      color: colors.paper,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: SheetControlsWidget.clearance),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: ScoreView(
              controller: scoreView,
              playhead: cursor,
              colors: colors,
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
      builder: (context, child) {
        final exported = store.exported;
        final savedNote = exported == null
            ? null
            : context.l10n.saved_to_x(exported);

        return BlankSheetClockComponent(
          running: store.running,
          onAdvance: onAdvance,
          child: Stack(
            fit: StackFit.expand,
            children: [
              child!,
              if (store.started == false) Center(child: status),
              Positioned(
                top: 8,
                right: 8,
                child: SheetControlsWidget(
                  paused: store.paused,
                  played: store.started,
                  onPause: onPause,
                  onExport: onExport,
                  onOpenExports: onOpenExports,
                  onClear: onClear,
                  clearTooltip: context.l10n.clear_the_sheet,
                  failed: store.failure != null,
                  note: store.failure != null
                      ? context.l10n.could_not_reach_the_exports
                      : savedNote,
                ),
              ),
            ],
          ),
        );
      },
      child: sheet,
    );
  }
}
