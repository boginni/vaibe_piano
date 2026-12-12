import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sound/sound_control_enum.dart';
import '../../../domain/dto/entities/sound_presets/built_in_sound_preset_enum.dart';
import '../../../domain/dto/entities/sound_presets/sound_preset_entity.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import 'sound_controls_component.dart';
import 'sound_preset_base_component.dart';
import '../controllers/sound_store.dart';
import '../../sound_presets/components/sound_presets_component.dart';
import '../../sound_presets/controllers/sound_presets_store.dart';
import 'sound_preview_button_component.dart';

class SoundChannelControlsButtonComponent extends StatelessWidget {
  const SoundChannelControlsButtonComponent({
    super.key,
    required this.soundStore,
    required this.presetsStore,
    required this.channel,
    required this.title,
    required this.onControl,
    required this.onPitchBend,
    required this.onPreview,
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
  final String title;
  final void Function(SoundControlEnum control, double value) onControl;
  final ValueChanged<double> onPitchBend;
  final void Function({required bool down}) onPreview;
  final ValueChanged<SoundPresetEntity> onApplyPreset;
  final ValueChanged<SoundPresetEntity> onOverwritePreset;
  final ValueChanged<BuiltInSoundPresetEnum> onRestorePreset;
  final VoidCallback onStartNaming;
  final VoidCallback onSavePreset;
  final ValueChanged<String> onDeletePreset;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TextButton.icon(
      onPressed: () => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(
            children: [
              Expanded(child: Text(title)),
              SoundPreviewButtonComponent(onPreview: onPreview),
            ],
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 520,
              child: ListenableBuilder(
                listenable: Listenable.merge([soundStore, presetsStore]),
                builder: (context, child) {
                  final state = soundStore.state;
                  final ready = state is SoundStoreReadyState
                      ? state.channels[channel]
                      : null;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      SoundPresetBaseComponent(
                        soundStore: soundStore,
                        presetsStore: presetsStore,
                        channel: channel,
                      ),
                      SoundControlsComponent(
                        controls: ready?.controls ?? const {},
                        pitchBend: ready?.pitchBend ?? 0,
                        onControl: ready == null ? null : onControl,
                        onPitchBend: ready == null ? null : onPitchBend,
                      ),
                      SoundPresetsComponent(
                        presets: presetsStore.value,
                        recent: presetsStore.recent,
                        nameField: presetsStore.name,
                        onApply: onApplyPreset,
                        onOverwrite: onOverwritePreset,
                        onRestore: onRestorePreset,
                        onStartNaming: onStartNaming,
                        onSave: onSavePreset,
                        onDelete: onDeletePreset,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.close),
            ),
          ],
        ),
      ),
      icon: const Icon(Icons.tune),
      label: Text(l10n.sound_controls),
    );
  }
}
