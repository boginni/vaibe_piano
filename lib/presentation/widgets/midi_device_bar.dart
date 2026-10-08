import 'package:flutter/material.dart';

import '../../domain/entities/midi_device.dart';
import '../controllers/piano_controller.dart';

/// Shows which MIDI keyboard is connected and lets the user switch.
class MidiDeviceBar extends StatelessWidget {
  const MidiDeviceBar({super.key, required this.controller});

  final PianoController controller;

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
          Text(
            'No MIDI keyboard found. Plug one in, it connects automatically.',
            style: theme.textTheme.bodyMedium,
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
        AnimatedOpacity(
          opacity: controller.pedalDown ? 1 : 0.35,
          duration: const Duration(milliseconds: 80),
          child: const Chip(label: Text('Sustain')),
        ),
      ],
    );
  }
}
