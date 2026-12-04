import 'package:flutter/material.dart';

import '../../domain/entities/audio_output.dart';
import '../../domain/entities/midi_device.dart';
import '../controllers/piano_controller.dart';
import 'instrument_menu.dart';

/// Shows which MIDI keyboard is connected and which audio output is in use,
/// and lets the user switch either.
class MidiDeviceBar extends StatelessWidget {
  const MidiDeviceBar({super.key, required this.controller});

  final PianoController controller;

  static const _systemDefault = 'System default';

  Widget _buildOutputMenu(ThemeData theme) {
    // The menu carries names because null, the system default, would read
    // as dismissing it.
    return PopupMenuButton<String>(
      tooltip: 'Audio output',
      enabled: controller.status == InstrumentStatus.ready,
      onSelected: (name) => controller.selectOutput(
        name == _systemDefault
            ? null
            : controller.outputs.firstWhere((output) => output.name == name),
      ),
      itemBuilder: (context) {
        // Outputs come and go, so look again each time the menu opens.
        controller.refreshOutputs();
        return [
          for (final name in [
            _systemDefault,
            ...controller.outputs.map((AudioOutput output) => output.name),
          ])
            CheckedPopupMenuItem(
              value: name,
              checked:
                  name == (controller.selectedOutput?.name ?? _systemDefault),
              child: Text(name),
            ),
        ];
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.speaker,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: Text(
                controller.selectedOutput?.name ?? _systemDefault,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
              ),
            ),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final connected = controller.connectedDevice;
    final devices = controller.devices;

    return Row(
      children: [
        Icon(
          Icons.circle,
          size: 10,
          color: connected != null
              ? Colors.greenAccent
              : theme.colorScheme.outline,
        ),
        const SizedBox(width: 10),
        if (devices.isEmpty)
          Flexible(
            child: Text(
              'No MIDI keyboard found. Plug one in, it connects automatically.',
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium,
            ),
          )
        else
          DropdownButton<MidiDevice?>(
            value: connected,
            underline: const SizedBox.shrink(),
            focusColor: Colors.transparent,
            items: [
              const DropdownMenuItem(value: null, child: Text('Disconnected')),
              for (final device in devices)
                DropdownMenuItem(value: device, child: Text(device.name)),
            ],
            onChanged: (device) => device == null
                ? controller.disconnect()
                : controller.connect(device),
          ),
        const Spacer(),
        InstrumentMenu(controller: controller),
        const SizedBox(width: 4),
        _buildOutputMenu(theme),
        const SizedBox(width: 12),
        AnimatedOpacity(
          opacity: controller.pedalDown ? 1 : 0.35,
          duration: const Duration(milliseconds: 80),
          child: const Chip(label: Text('Sustain')),
        ),
      ],
    );
  }
}
