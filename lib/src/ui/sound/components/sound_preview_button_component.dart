import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class SoundPreviewButtonComponent extends StatelessWidget {
  const SoundPreviewButtonComponent({
    super.key,
    required this.onStartPreview,
    required this.onStopPreview,
  });

  final VoidCallback onStartPreview;
  final VoidCallback onStopPreview;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: context.l10n.plays_a_c_major_chord_while_held,
      child: Listener(
        onPointerDown: (_) => onStartPreview(),
        onPointerUp: (_) => onStopPreview(),
        onPointerCancel: (_) => onStopPreview(),
        child: FilledButton.tonalIcon(
          onPressed: () {},
          icon: const Icon(Icons.play_arrow),
          label: Text(context.l10n.hold_to_preview),
        ),
      ),
    );
  }
}
