import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';

class SettingsSectionComponent extends StatelessWidget {
  const SettingsSectionComponent({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(title, style: context.textTheme.labelLarge),
        child,
      ],
    );
  }
}
