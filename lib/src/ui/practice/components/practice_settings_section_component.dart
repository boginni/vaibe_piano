import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';

// A titled group in the settings panel.
class PracticeSettingsSectionComponent extends StatelessWidget {
  const PracticeSettingsSectionComponent({
    super.key,
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Row(
          spacing: 8,
          children: [
            Icon(icon, size: 20, color: context.colorScheme.primary),
            Text(title, style: context.textTheme.titleSmall),
          ],
        ),
        ...children,
      ],
    ),
  );
}
