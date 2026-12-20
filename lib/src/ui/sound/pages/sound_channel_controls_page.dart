import 'dart:async';

import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../components/sound_channel_controls_component.dart';
import '../controllers/sound_controller.dart';

class SoundChannelControlsPage extends StatelessWidget {
  const SoundChannelControlsPage({
    super.key,
    required this.controller,
    required this.channel,
    this.enabled = true,
  });

  final SoundController controller;
  final SynthChannelEntity channel;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final presets = controller.soundPresetsController;

    return SoundChannelControlsComponent(
      soundStore: controller.store,
      presetsStore: presets.store,
      channel: channel,
      enabled: enabled,
      onControl: (control, value) =>
          controller.setControl(channel, control, value),
      onPitchBend: (amount) => controller.setPitchBend(channel, amount),
      onStartPreview: () =>
          controller.chordPreviewController.startPreview(channel),
      onStopPreview: () =>
          controller.chordPreviewController.stopPreview(channel),
      onApplyPreset: (preset) {
        controller.applyPreset(channel, preset);

        unawaited(presets.used(preset));
      },
      onOverwritePreset: (preset) =>
          controller.overwritePreset(channel, preset),
      onRestorePreset: presets.restore,
      onStartNaming: presets.startNaming,
      onSavePreset: () => controller.savePreset(channel),
      onDeletePreset: presets.delete,
    );
  }
}
