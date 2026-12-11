import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../app/widgets/sheet_controls_widget.dart';
import '../controllers/play_along_session_store.dart';

// Over the song's sheet, the same buttons as over the blank sheet: pause
// practice, export what was played, open the exports' folder, clear what
// was drawn.
class PlayAlongSessionControlsComponent extends StatelessWidget {
  const PlayAlongSessionControlsComponent({
    super.key,
    required this.store,
    required this.onPause,
    required this.onExport,
    required this.onOpenExports,
    required this.onClear,
  });

  final PlayAlongSessionStore store;
  final VoidCallback onPause;
  final VoidCallback onExport;
  final VoidCallback onOpenExports;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, child) {
      final l10n = context.l10n;
      return SheetControlsWidget(
        paused: store.paused,
        played: store.started,
        onPause: onPause,
        onExport: onExport,
        onOpenExports: onOpenExports,
        onClear: onClear,
        clearTooltip: l10n.clear_what_was_drawn,
        failed: store.failure != null,
        note: store.failure != null
            ? l10n.could_not_reach_the_exports
            : store.exported == null
            ? null
            : l10n.saved_to_x(store.exported!),
      );
    },
  );
}
