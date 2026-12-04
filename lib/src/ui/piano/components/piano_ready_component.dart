import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/note_name.dart';
import '../../app/extensions/context_extensions.dart';
import 'piano_failure_component.dart';

class PianoReadyComponent extends StatelessWidget {
  const PianoReadyComponent({
    super.key,
    required this.pressedNotes,
    required this.failure,
  });

  final Set<int> pressedNotes;
  final Failure? failure;

  @override
  Widget build(BuildContext context) {
    final failure = this.failure;
    if (failure != null) {
      return PianoFailureComponent(failure: failure);
    }
    if (pressedNotes.isEmpty) {
      return Text(
        context.l10n.play_your_midi_keyboard_or_your_computer_keyboard,
        textAlign: TextAlign.center,
        style: context.textTheme.bodyLarge?.copyWith(
          color: context.colorScheme.onSurfaceVariant,
        ),
      );
    }
    final notes = pressedNotes.toList()..sort();
    return Text(
      notes.map(NoteName.letter).join('  '),
      style: context.textTheme.displayMedium?.copyWith(
        color: context.colorScheme.primary,
      ),
    );
  }
}
