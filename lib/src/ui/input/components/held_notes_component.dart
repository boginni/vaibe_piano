import 'package:flutter/material.dart';

import '../../../domain/dto/entities/note_name.dart';
import '../../app/extensions/context_extensions.dart';

// The notes being played, large; while there are none, how to play them.
class HeldNotesComponent extends StatelessWidget {
  const HeldNotesComponent({
    super.key,
    required this.notes,
    required this.hints,
  });

  final Set<int> notes;

  // One line per way to play that is on right now.
  final List<String> hints;

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          for (final hint in hints)
            Text(
              hint,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyLarge?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      );
    }
    final sorted = notes.toList()..sort();
    return Text(
      sorted.map(NoteName.letter).join('  '),
      style: context.textTheme.displayMedium?.copyWith(
        color: context.colorScheme.primary,
      ),
    );
  }
}
