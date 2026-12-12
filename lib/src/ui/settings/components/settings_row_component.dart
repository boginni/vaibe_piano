import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';

// A setting's name and what it does, with its control at the end.
class SettingsRowComponent extends StatelessWidget {
  const SettingsRowComponent({
    super.key,
    required this.title,
    required this.child,
    this.explanation,
  });

  final String title;
  final String? explanation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final explanation = this.explanation;
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.textTheme.bodyMedium),
              if (explanation != null)
                Text(
                  explanation,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        child,
      ],
    );
  }
}
