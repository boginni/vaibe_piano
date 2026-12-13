import 'package:flutter/material.dart';

import '../../../domain/dto/entities/note_name_entity.dart';
import '../../app/extensions/context_extensions.dart';

class HeldNotesComponent extends StatelessWidget {
  const HeldNotesComponent({
    super.key,
    required this.notes,
    required this.noteNames,
  });

  final Set<int> notes;
  final List<String> noteNames;

  @override
  Widget build(BuildContext context) {
    final sorted = notes.toList()..sort();

    return Text(
      sorted.map((n) => NoteNameEntity(n).named(noteNames)).join('  '),
      style: context.textTheme.displayMedium?.copyWith(
        color: context.colorScheme.primary,
      ),
    );
  }
}
