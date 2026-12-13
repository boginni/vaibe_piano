import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';

class MicrophonePitchExplanationComponent extends StatelessWidget {
  const MicrophonePitchExplanationComponent(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text,
        style: context.textTheme.bodySmall?.copyWith(
          color: context.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
