import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';

/// The SoundFont's name, where it is and, once read, what it holds.
class SoundFontPreviewHeaderComponent extends StatelessWidget {
  const SoundFontPreviewHeaderComponent({
    super.key,
    required this.name,
    required this.path,
    required this.details,
  });

  final String name;
  final String path;
  final String? details;

  @override
  Widget build(BuildContext context) {
    final details = this.details;

    final hint = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(name, style: context.textTheme.headlineSmall),
          Text(
            path,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: hint,
          ),
          if (details != null) Text(details, style: hint),
        ],
      ),
    );
  }
}
