import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';

class SoundPresetsHeaderComponent extends StatelessWidget {
  const SoundPresetsHeaderComponent(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Text(
        text,
        style: context.textTheme.labelSmall?.copyWith(
          color: context.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
