import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class SoundPresetOverwriteButtonComponent extends StatelessWidget {
  const SoundPresetOverwriteButtonComponent({
    super.key,
    required this.onPressed,
  });

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.l10n.save_the_current_settings_into_this_preset,
      icon: const Icon(Icons.save_outlined, size: 18),
      onPressed: onPressed,
    );
  }
}
