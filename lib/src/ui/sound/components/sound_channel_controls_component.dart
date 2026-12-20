import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sound/sound_control_enum.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../../domain/dto/entities/sound_presets/built_in_sound_preset_enum.dart';
import '../../../domain/dto/entities/sound_presets/sound_preset_entity.dart';
import '../../sound_presets/components/sound_presets_component.dart';
import '../../sound_presets/controllers/sound_presets_store.dart';
import '../controllers/sound_store.dart';
import 'sound_controls_component.dart';
import 'sound_preset_base_component.dart';
import 'sound_preview_button_component.dart';

class SoundChannelControlsComponent extends StatelessWidget {
  const SoundChannelControlsComponent({
    super.key,
    required this.soundStore,
    required this.presetsStore,
    required this.channel,
    required this.enabled,
    required this.onControl,
    required this.onPitchBend,
    required this.onStartPreview,
    required this.onStopPreview,
    required this.onApplyPreset,
    required this.onOverwritePreset,
    required this.onRestorePreset,
    required this.onStartNaming,
    required this.onSavePreset,
    required this.onDeletePreset,
  });

  final SoundStore soundStore;
  final SoundPresetsStore presetsStore;
  final SynthChannelEntity channel;
  final bool enabled;
  final void Function(SoundControlEnum control, double value) onControl;
  final ValueChanged<double> onPitchBend;
  final VoidCallback onStartPreview;
  final VoidCallback onStopPreview;
  final ValueChanged<SoundPresetEntity> onApplyPreset;
  final ValueChanged<SoundPresetEntity> onOverwritePreset;
  final ValueChanged<BuiltInSoundPresetEnum> onRestorePreset;
  final VoidCallback onStartNaming;
  final VoidCallback onSavePreset;
  final ValueChanged<String> onDeletePreset;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([soundStore, presetsStore]),
      builder: (context, child) {
        final state = soundStore.state;

        final ready = state is SoundStoreSuccessState
            ? state.channels[channel]
            : null;
        final isEnabled = enabled && ready != null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              spacing: 12,
              children: [
                SoundPresetsComponent(
                  presets: presetsStore.value,
                  recent: presetsStore.recent,
                  nameField: presetsStore.name,
                  enabled: isEnabled,
                  onApply: onApplyPreset,
                  onOverwrite: onOverwritePreset,
                  onRestore: onRestorePreset,
                  onStartNaming: onStartNaming,
                  onSave: onSavePreset,
                  onDelete: onDeletePreset,
                ),
                Expanded(
                  child: SoundPresetBaseComponent(
                    soundStore: soundStore,
                    presetsStore: presetsStore,
                    channel: channel,
                  ),
                ),
                SoundPreviewButtonComponent(
                  onStartPreview: onStartPreview,
                  onStopPreview: onStopPreview,
                ),
              ],
            ),
            SoundControlsComponent(
              controls: ready?.controls ?? const {},
              pitchBend: ready?.pitchBend ?? 0,
              onControl: isEnabled ? onControl : null,
              onPitchBend: isEnabled ? onPitchBend : null,
            ),
          ],
        );
      },
    );
  }
}
