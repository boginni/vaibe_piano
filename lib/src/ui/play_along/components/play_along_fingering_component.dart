import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/play_along/fingering_paste_entity.dart';
import '../../../domain/dto/entities/play_along/fingering_request_mode_enum.dart';

class PlayAlongFingeringComponent extends StatelessWidget {
  const PlayAlongFingeringComponent({
    super.key,
    required this.shown,
    required this.hasFingering,
    required this.explain,
    required this.onShown,
    required this.onExplain,
    required this.onAsk,
    required this.onPaste,
    required this.onRetry,
    required this.onClear,
  });

  final bool shown;
  final bool hasFingering;
  final bool explain;
  final ValueChanged<bool> onShown;
  final ValueChanged<bool> onExplain;
  final Future<void> Function(FingeringRequestModeEnum mode) onAsk;
  final Future<FingeringPasteEntity?> Function() onPaste;
  final Future<void> Function() onRetry;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FilterChip(
          avatar: const Icon(Icons.back_hand_outlined),
          label: Text(l10n.fingering),
          tooltip: l10n.show_the_fingering_on_the_sheet_and_the_keys,
          selected: shown && hasFingering,
          onSelected: hasFingering ? onShown : null,
        ),
        MenuAnchor(
          menuChildren: [
            MenuItemButton(
              leadingIcon: const Icon(Icons.content_copy),
              onPressed: () =>
                  _askForFingering(context, FingeringRequestModeEnum.normal),
              child: Text(l10n.copy_a_fingering_request),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.fact_check_outlined),
              onPressed: () =>
                  _askForFingering(context, FingeringRequestModeEnum.safe),
              child: Text(l10n.copy_a_fingering_request_in_safe_mode),
            ),
            const Divider(),
            CheckboxMenuButton(
              value: explain,
              onChanged: (isOn) => onExplain(isOn ?? false),
              closeOnActivate: false,
              child: Text(l10n.ask_for_a_short_explanation),
            ),
          ],
          builder: (context, menu, child) {
            return IconButton(
              tooltip: l10n.ask_a_chat_for_fingering,
              onPressed: () => menu.isOpen ? menu.close() : menu.open(),
              icon: const Icon(Icons.forum_outlined),
            );
          },
        ),
        IconButton(
          tooltip: l10n.paste_fingering,
          onPressed: () => _pasteAnswer(context),
          icon: const Icon(Icons.content_paste),
        ),
        if (hasFingering)
          IconButton(
            tooltip: l10n.clear_fingering,
            onPressed: () => _confirmClear(context),
            icon: const Icon(Icons.backspace_outlined),
          ),
      ],
    );
  }

  Future<void> _askForFingering(
    BuildContext context,
    FingeringRequestModeEnum mode,
  ) async {
    final copied = context.l10n.copied_paste_it_into_the_chat;
    final messenger = ScaffoldMessenger.of(context);

    await onAsk(mode);
    messenger.showSnackBar(SnackBar(content: Text(copied)));
  }

  Future<void> _pasteAnswer(BuildContext context) async {
    final l10n = context.l10n;

    final messenger = ScaffoldMessenger.of(context);

    final pasted = await onPaste();

    if (pasted == null) {
      return;
    }

    final text = switch (pasted) {
      FingeringPasteEntity(asked: false) =>
        l10n.copy_a_fingering_request_for_this_song_first,
      FingeringPasteEntity(found: 0) =>
        l10n.no_fingering_found_on_the_clipboard,
      FingeringPasteEntity(failed: 0) => l10n.fingering_for_x_notes(
        pasted.notes,
      ),
      FingeringPasteEntity(canRetry: true) =>
        l10n.fingering_for_x_notes_y_lines_did_not_fit(
          pasted.notes,
          pasted.failed,
        ),
      _ => l10n.x_lines_still_did_not_fit_their_fingering_was_not_kept(
        pasted.failed,
      ),
    };

    messenger.showSnackBar(
      SnackBar(
        content: Text(text),
        duration: Duration(seconds: pasted.canRetry ? 10 : 4),
        action: pasted.canRetry
            ? SnackBarAction(
                label: l10n.copy_a_retry,
                onPressed: () async {
                  await onRetry();
                  messenger.showSnackBar(
                    SnackBar(content: Text(l10n.copied_paste_it_into_the_chat)),
                  );
                },
              )
            : null,
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final l10n = context.l10n;
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.clear_fingering),
          content: Text(l10n.every_finger_of_this_song_is_removed),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.clear),
            ),
          ],
        );
      },
    );

    if (shouldClear ?? false) {
      onClear();
    }
  }
}
