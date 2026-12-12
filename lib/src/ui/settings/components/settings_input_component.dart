import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/failure_extensions.dart';
import '../../devices/controllers/microphone_input_store.dart';
import '../../devices/controllers/midi_input_store.dart';
import 'settings_section_component.dart';

// What can be played with, each switched on or off.
class SettingsInputComponent extends StatelessWidget {
  const SettingsInputComponent({
    super.key,
    required this.computerKeyboard,
    required this.midiStore,
    required this.microphoneStore,
    required this.onComputerKeyboard,
    required this.onConnect,
    required this.onDisconnect,
    required this.onPitchDetection,
  });

  final bool computerKeyboard;
  final MidiInputStore midiStore;
  final MicrophoneInputStore microphoneStore;
  final ValueChanged<bool> onComputerKeyboard;
  final ValueChanged<MidiDeviceEntity> onConnect;
  final VoidCallback onDisconnect;
  final ValueChanged<bool> onPitchDetection;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hint = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    final error = hint?.copyWith(color: context.colorScheme.error);
    return ListenableBuilder(
      listenable: Listenable.merge([midiStore, microphoneStore]),
      builder: (context, child) {
        final devices = midiStore.status.devices;
        final connected = midiStore.status.connected;
        final midiFailure = midiStore.failure;
        final microphoneFailure = microphoneStore.failure;
        return SettingsSectionComponent(
          title: l10n.devices,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.what_is_switched_on_can_be_played_all_at_the_same_time,
                style: hint,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.keyboard_outlined),
                title: Text(l10n.computer_keyboard),
                subtitle: Text(l10n.use_a_on_your_computer_keyboard),
                value: computerKeyboard,
                onChanged: onComputerKeyboard,
              ),
              if (devices.isEmpty)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.piano),
                  title: Text(l10n.midi_keyboard),
                  subtitle: Text(
                    midiFailure?.message(context) ??
                        l10n.no_midi_keyboard_found_plug_one_in,
                    style: midiFailure == null ? null : error,
                  ),
                  value: false,
                  onChanged: null,
                ),
              for (final device in devices)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.piano),
                  title: Text(device.name),
                  subtitle: Text(
                    device == connected
                        ? l10n.midi_keyboard_connected
                        : l10n.midi_keyboard_not_connected,
                  ),
                  value: device == connected,
                  onChanged: (on) => on ? onConnect(device) : onDisconnect(),
                ),
              if (devices.isNotEmpty && midiFailure != null)
                Text(midiFailure.message(context), style: error),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.graphic_eq),
                title: Text(l10n.pitch_detection),
                subtitle: Text(
                  microphoneFailure?.message(context) ??
                      l10n.microphone_x(
                        microphoneStore.selected?.name ?? l10n.system_default,
                      ),
                  style: microphoneFailure == null ? null : error,
                ),
                value: microphoneStore.listening,
                onChanged: microphoneStore.starting ? null : onPitchDetection,
              ),
            ],
          ),
        );
      },
    );
  }
}
