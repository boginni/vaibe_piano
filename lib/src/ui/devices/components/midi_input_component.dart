import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../../domain/dto/entities/devices/midi_input_status_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/failure_extensions.dart';

class MidiInputComponent extends StatelessWidget {
  const MidiInputComponent({
    super.key,
    required this.status,
    required this.onConnect,
    required this.onDisconnect,
    this.lines = 1,
    this.failure,
  });

  final MidiInputStatusEntity status;
  final Failure? failure;
  final ValueChanged<MidiDeviceEntity> onConnect;
  final VoidCallback onDisconnect;
  final int lines;

  @override
  Widget build(BuildContext context) {
    final connectedDevice = status.connected;
    final failure = this.failure;

    return Row(
      children: [
        Icon(
          Icons.circle,
          size: 10,
          color: connectedDevice != null
              ? context.colorScheme.primary
              : context.colorScheme.outline,
        ),
        const SizedBox(width: 10),
        if (status.devices.isEmpty)
          Flexible(
            child: Text(
              context.l10n.no_midi_keyboard_found_plug_one_in,
              maxLines: lines,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodyMedium,
            ),
          )
        else
          DropdownButton<MidiDeviceEntity?>(
            value: connectedDevice,
            underline: const SizedBox.shrink(),
            focusColor: Colors.transparent,
            items: [
              DropdownMenuItem(
                child: Text(context.l10n.disconnected),
              ),

              for (final device in status.devices)
                DropdownMenuItem(value: device, child: Text(device.name)),
            ],
            onChanged: (device) =>
                device == null ? onDisconnect() : onConnect(device),
          ),
        if (failure != null) ...[
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              failure.message(context),
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.error,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
