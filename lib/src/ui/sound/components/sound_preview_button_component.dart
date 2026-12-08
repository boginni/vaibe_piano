import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class SoundPreviewButtonComponent extends StatelessWidget {
  const SoundPreviewButtonComponent({
    super.key,
    required this.onPreview,
  });

  final void Function({required bool down}) onPreview;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: context.l10n.plays_a_c_major_chord_while_held,
    child: Listener(
      onPointerDown: (_) => onPreview(down: true),
      onPointerUp: (_) => onPreview(down: false),
      onPointerCancel: (_) => onPreview(down: false),
      child: FilledButton.tonalIcon(
        onPressed: () {},
        icon: const Icon(Icons.play_arrow),
        label: Text(context.l10n.hold_to_preview),
      ),
    ),
  );
}
