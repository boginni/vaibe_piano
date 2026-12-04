import 'dart:convert';

import '../../../domain/dto/entities/midi_device_entity.dart';

class MidiDeviceModel extends MidiDeviceEntity {
  const MidiDeviceModel({required super.id, required super.name});

  static final _clientPattern = RegExp(r"^client (\d+): '(.*)' \[(.*)\]$");
  static final _portPattern = RegExp(r"^\s+(\d+) '(.*)'$");

  // Hardware input ports in the output of `aconnect -i`.
  static List<MidiDeviceModel> listFromAconnect(String listing) {
    final devices = <MidiDeviceModel>[];
    String? client;
    String? clientName;
    for (final line in const LineSplitter().convert(listing)) {
      final clientMatch = _clientPattern.firstMatch(line);
      if (clientMatch != null) {
        // Only sound cards: skips the system timer, MIDI Through and the
        // ports other applications expose.
        final isHardware = clientMatch.group(3)!.contains('card=');
        client = isHardware ? clientMatch.group(1) : null;
        clientName = clientMatch.group(2);
        continue;
      }
      final portMatch = _portPattern.firstMatch(line);
      if (portMatch == null || client == null) {
        continue;
      }
      final port = int.parse(portMatch.group(1)!);
      devices.add(
        MidiDeviceModel(
          id: '$client:$port',
          name: port == 0 ? clientName! : '$clientName (port ${port + 1})',
        ),
      );
    }
    return devices;
  }
}
