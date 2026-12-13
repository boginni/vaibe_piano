import 'package:flutter/material.dart';

import '../../../settings/components/settings_metronome_component.dart';
import '../../controllers/shell_controller.dart';

class SettingsMetronomePage extends StatelessWidget {
  const SettingsMetronomePage({
    super.key,
    required this.controller,
  });

  final ShellController controller;

  @override
  Widget build(BuildContext context) {
    final metronome = controller.metronomeController;

    return ListenableBuilder(
      listenable: metronome.store,
      builder: (context, child) {
        return SettingsMetronomeComponent(
          settings: metronome.store.inSongBeats,
          following: metronome.store.following,
          onBeatsPerBar: metronome.setBeatsPerBar,
          onTickSound: metronome.setTickSound,
          onRhythm: metronome.setRhythm,
          onAccent: metronome.setAccent,
          previewing: metronome.store.previewing,
          onPreviewSound: metronome.previewSound,
          onPreviewRhythm: metronome.previewRhythm,
        );
      },
    );
  }
}
