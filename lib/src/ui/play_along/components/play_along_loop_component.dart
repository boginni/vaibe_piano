import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/play_along/selection_export_enum.dart';
import '../../app/extensions/context_extensions.dart';

class PlayAlongLoopComponent extends StatelessWidget {
  const PlayAlongLoopComponent({
    super.key,
    required this.loopStart,
    required this.loopEnd,
    required this.beatsPerBar,
    required this.onStart,
    required this.onEnd,
    required this.onClear,
    required this.onExport,
  });

  final double? loopStart;
  final double? loopEnd;
  final int beatsPerBar;
  final VoidCallback onStart;
  final VoidCallback onEnd;
  final VoidCallback onClear;
  final ValueChanged<SelectionExportEnum> onExport;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final start = loopStart;

    final end = loopEnd;

    final firstBar = start == null ? 1 : (start / beatsPerBar).floor() + 1;
    final lastBar = end == null ? null : (end / beatsPerBar).floor() + 1;
    final String label;

    if (lastBar != null) {
      label = lastBar == firstBar
          ? l10n.bar_x(firstBar)
          : l10n.bars_x_y(firstBar, lastBar);
    } else {
      label = start == null ? l10n.loop : l10n.from_bar_x(firstBar);
    }

    final isLoopSet = start != null || end != null;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(
          color: isLoopSet
              ? context.colorScheme.primary
              : context.colorScheme.outlineVariant,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: l10n.start_the_loop_at_the_cursors_note,
            onPressed: onStart,
            icon: const Icon(Icons.first_page),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.repeat,
                size: 16,
                color: isLoopSet
                    ? context.colorScheme.primary
                    : context.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Text(label),
            ],
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: l10n.end_the_loop_with_the_cursors_note,
            onPressed: onEnd,
            icon: const Icon(Icons.last_page),
          ),
          MenuAnchor(
            menuChildren: [
              for (final exportFormat in SelectionExportEnum.values)
                MenuItemButton(
                  leadingIcon: const Icon(Icons.content_copy),
                  onPressed: () => onExport(exportFormat),
                  child: Text(switch (exportFormat) {
                    SelectionExportEnum.text =>
                      l10n.copy_as_text_to_paste_into_a_chat,
                  }),
                ),
            ],
            builder: (context, menu, child) {
              return IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: isLoopSet
                    ? l10n.export_the_loop
                    : l10n.export_the_song,
                onPressed: () => menu.isOpen ? menu.close() : menu.open(),
                icon: const Icon(Icons.ios_share, size: 18),
              );
            },
          ),
          if (isLoopSet)
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: l10n.clear_the_loop,
              onPressed: onClear,
              icon: const Icon(Icons.close, size: 18),
            ),
        ],
      ),
    );
  }
}
