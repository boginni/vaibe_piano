import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/app_store.dart';

/// Pops with whether to quit.
class AppQuitDialogComponent extends StatelessWidget {
  const AppQuitDialogComponent({
    super.key,
    required this.store,
    required this.onDontAskAgain,
  });

  final AppStore store;
  final ValueChanged<bool> onDontAskAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      title: Text(l10n.quit_vaibe_piano),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.what_is_playing_goes_on_until_you_quit),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: store,
            builder: (context, child) {
              return CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: store.dontAskAgain,
                onChanged: (on) {
                  onDontAskAgain(on ?? false);
                },
                title: Text(l10n.dont_ask_again),
                subtitle: Text(
                  l10n.you_can_turn_it_back_on_in_settings_general,
                ),
              );
            },
          ),
        ],
      ),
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
