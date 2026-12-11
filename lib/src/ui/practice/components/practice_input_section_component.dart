import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/microphone_entity.dart';
import '../../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_shortcut_enum.dart';
import '../../../domain/dto/entities/note_name.dart';
import '../../../domain/dto/entities/devices/pitch_settings_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../devices/components/microphone_input_component.dart';
import '../../devices/components/microphone_pitch_settings_component.dart';
import '../../devices/components/microphone_tuner_component.dart';
import '../../devices/components/midi_input_component.dart';
import '../../devices/controllers/microphone_input_store.dart';
import '../../devices/controllers/microphone_tuner_store.dart';
import '../../devices/controllers/midi_input_store.dart';
import '../../midi_shortcuts/components/midi_shortcut_key_component.dart';
import '../../midi_shortcuts/controllers/midi_shortcuts_store.dart';
import '../../shell/components/shell_panel_section_component.dart';

class PracticeInputSectionComponent extends StatelessWidget {
  const PracticeInputSectionComponent({
    super.key,
    required this.midiInputStore,
    required this.microphoneStore,
    required this.tunerStore,
    required this.shortcutsStore,
    required this.onConnect,
    required this.onDisconnect,
    required this.onMicrophone,
    required this.onOpenMicrophones,
    required this.onSelectMicrophone,
    required this.onTogglePitchSettings,
    required this.onPitchSettings,
    required this.onLearnShortcut,
    required this.onClearShortcut,
    required this.noteNames,
  });

  final MidiInputStore midiInputStore;
  final MicrophoneInputStore microphoneStore;
  final MicrophoneTunerStore tunerStore;
  final MidiShortcutsStore shortcutsStore;
  final ValueChanged<MidiDeviceEntity> onConnect;
  final VoidCallback onDisconnect;
  final ValueChanged<bool> onMicrophone;
  final VoidCallback onOpenMicrophones;
  final ValueChanged<MicrophoneEntity?> onSelectMicrophone;
  final VoidCallback onTogglePitchSettings;
  final ValueChanged<PitchSettingsEntity> onPitchSettings;
  final ValueChanged<MidiShortcutEnum> onLearnShortcut;
  final ValueChanged<MidiShortcutEnum> onClearShortcut;
  final List<String> noteNames;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ShellPanelSectionComponent(
      icon: Icons.input,
      title: l10n.input,
      children: [
        ListenableBuilder(
          listenable: midiInputStore,
          builder: (context, child) => MidiInputComponent(
            status: midiInputStore.status,
            failure: midiInputStore.failure,
            onConnect: onConnect,
            onDisconnect: onDisconnect,
          ),
        ),
        ListenableBuilder(
          listenable: microphoneStore,
          builder: (context, child) {
            final mic = microphoneStore;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (mic.listening)
                  ListenableBuilder(
                    listenable: tunerStore,
                    builder: (context, child) => MicrophoneTunerComponent(
                      pitches: tunerStore.pitches,
                      noteNames: noteNames,
                    ),
                  ),
                MicrophoneInputComponent(
                  listening: mic.listening,
                  starting: mic.starting,
                  failure: mic.failure,
                  onListening: onMicrophone,
                  microphones: mic.microphones,
                  selected: mic.selected,
                  onOpen: onOpenMicrophones,
                  onSelect: onSelectMicrophone,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: onTogglePitchSettings,
                    icon: Icon(
                      mic.pitchSettingsOpen ? Icons.expand_less : Icons.tune,
                      size: 18,
                    ),
                    label: Text(l10n.pitch_detection),
                  ),
                ),
                if (mic.pitchSettingsOpen)
                  MicrophonePitchSettingsComponent(
                    settings: mic.pitchSettings,
                    onChanged: onPitchSettings,
                  ),
              ],
            );
          },
        ),
        Text(
          l10n.use_a_on_your_computer_keyboard,
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        Row(
          children: [
            Expanded(child: Text(l10n.start_over_key)),
            ValueListenableBuilder(
              valueListenable: shortcutsStore,
              builder: (context, keys, child) => MidiShortcutKeyComponent(
                keyName: switch (keys.keys[MidiShortcutEnum.startOver]) {
                  final note? => NoteName.named(note, noteNames),
                  null => null,
                },
                learning: keys.learning == MidiShortcutEnum.startOver,
                onLearn: () => onLearnShortcut(MidiShortcutEnum.startOver),
                onClear: () => onClearShortcut(MidiShortcutEnum.startOver),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
