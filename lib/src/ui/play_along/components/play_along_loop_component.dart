import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';

// A first and a last note, set at the cursor (tap a note on the sheet).
class PlayAlongLoopComponent extends StatelessWidget {
  const PlayAlongLoopComponent({
    super.key,
    required this.loopStart,
    required this.loopEnd,
    required this.beatsPerBar,
    required this.onStart,
    required this.onEnd,
    required this.onClear,
  });

  final double? loopStart;
  final double? loopEnd;
  final int beatsPerBar;
  final VoidCallback onStart;
  final VoidCallback onEnd;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final start = loopStart;
    final end = loopEnd;
    final first = start == null ? 1 : (start / beatsPerBar).floor() + 1;
    final label = switch ((start, end)) {
      (_, final double end) when (end / beatsPerBar).floor() + 1 == first =>
        l10n.bar_x(first),
      (_, final double end) => l10n.bars_x_y(
        first,
        (end / beatsPerBar).floor() + 1,
      ),
      (double(), null) => l10n.from_bar_x(first),
      (null, null) => l10n.loop,
    };
    final set = start != null || end != null;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(
          color: set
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
                color: set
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
          if (set)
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
