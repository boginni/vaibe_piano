import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';

// A line over a sheet that can be selected and copied.
class SheetNoteWidget extends StatelessWidget {
  const SheetNoteWidget(this.text, {super.key, this.failed = false});

  final String text;
  final bool failed;

  @override
  Widget build(BuildContext context) => Card.filled(
    margin: EdgeInsets.zero,
    color: failed ? context.colorScheme.errorContainer : null,
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SelectableText(
          text,
          style: context.textTheme.bodySmall?.copyWith(
            color: failed ? context.colorScheme.onErrorContainer : null,
          ),
        ),
      ),
    ),
  );
}
