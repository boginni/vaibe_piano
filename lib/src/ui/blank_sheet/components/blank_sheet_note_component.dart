import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';

// A line of text over the sheet that can be selected and copied.
class BlankSheetNoteComponent extends StatelessWidget {
  const BlankSheetNoteComponent(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Card.filled(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SelectableText(text, style: context.textTheme.bodySmall),
      ),
    ),
  );
}
