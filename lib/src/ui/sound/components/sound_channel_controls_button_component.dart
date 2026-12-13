import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class SoundChannelControlsButtonComponent extends StatelessWidget {
  const SoundChannelControlsButtonComponent({
    super.key,
    required this.title,
    required this.controls,
  });

  final String title;
  final Widget controls;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => showDialog<void>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(title),
            content: SingleChildScrollView(
              child: SizedBox(width: 520, child: controls),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(context.l10n.close),
              ),
            ],
          );
        },
      ),
      icon: const Icon(Icons.tune),
      label: Text(context.l10n.sound_controls),
    );
  }
}
