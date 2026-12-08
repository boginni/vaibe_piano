import 'package:flutter/material.dart';

import '../../../domain/dto/entities/note_name.dart';
import '../../app/extensions/context_extensions.dart';

class HeldNotesComponent extends StatelessWidget {
  const HeldNotesComponent({
    super.key,
    required this.notes,
    required this.hints,
    required this.noteNames,
  });

  final Set<int> notes;

  final List<String> hints;
  final List<String> noteNames;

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
      sorted.map((n) => NoteName.named(n, noteNames)).join('  '),
      style: context.textTheme.displayMedium?.copyWith(
        color: context.colorScheme.primary,
      ),
    );
  }
}
