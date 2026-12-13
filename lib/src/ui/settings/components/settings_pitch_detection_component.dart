import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/microphone_entity.dart';
import '../../../domain/dto/entities/devices/pitch_settings_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../devices/components/microphone_input_component.dart';
import '../../devices/components/microphone_pitch_presets_component.dart';
import '../../devices/components/microphone_pitch_settings_component.dart';
import '../../devices/components/microphone_tuner_component.dart';
import '../../devices/controllers/microphone_input_store.dart';
import '../../devices/controllers/microphone_tuner_store.dart';
import 'settings_row_component.dart';
import 'settings_section_component.dart';

class SettingsPitchDetectionComponent extends StatelessWidget {
  const SettingsPitchDetectionComponent({
    super.key,
    required this.store,
    required this.tunerStore,
    required this.noteNames,
    required this.onOpenMicrophones,
    required this.onSelectMicrophone,
    required this.onToggleFineTuning,
    required this.onSettings,
  });

  final MicrophoneInputStore store;
  final MicrophoneTunerStore tunerStore;
  final List<String> noteNames;
  final VoidCallback onOpenMicrophones;
  final ValueChanged<MicrophoneEntity?> onSelectMicrophone;
  final VoidCallback onToggleFineTuning;
  final ValueChanged<PitchSettingsEntity> onSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SettingsSectionComponent(
      title: l10n.pitch_detection,
      child: ListenableBuilder(
        listenable: store,
        builder: (context, child) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              SettingsRowComponent(
                title: l10n.microphone,
                explanation: l10n
                    .the_microphone_finds_the_notes_of_any_instrument_by_their_pitch,
                child: MicrophoneInputComponent(
                  store: store,
                  onOpen: onOpenMicrophones,
                  onSelect: onSelectMicrophone,
                ),
              ),
              if (store.listening)
                ListenableBuilder(
                  listenable: tunerStore,
                  builder: (context, child) {
                    return MicrophoneTunerComponent(
                      pitches: tunerStore.pitches,
                      noteNames: noteNames,
                    );
                  },
                ),
              Text(l10n.presets, style: context.textTheme.labelLarge),
              Text(
                l10n.pick_what_the_microphone_hears_each_preset_sets_the_fine_tuning,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              MicrophonePitchPresetsComponent(
                settings: store.pitchSettings,
                onChanged: onSettings,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: onToggleFineTuning,
                  icon: Icon(
                    store.pitchSettingsOpen ? Icons.expand_less : Icons.tune,
                    size: 18,
                  ),
                  label: Text(l10n.fine_tuning),
                ),
              ),
              if (store.pitchSettingsOpen)
                MicrophonePitchSettingsComponent(
                  settings: store.pitchSettings,
                  onChanged: onSettings,
                ),
            ],
          );
        },
      ),
    );
  }
}
