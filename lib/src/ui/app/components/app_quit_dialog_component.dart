import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

/// Pops with whether to quit.
class AppQuitDialogComponent extends StatelessWidget {
  const AppQuitDialogComponent({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      title: Text(l10n.quit_vaibe_piano),
      content: Text(l10n.what_is_playing_goes_on_until_you_quit),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.quit),
        ),
        FilledButton(
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.keep_open),
        ),
      ],
    );
  }
}
