import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/repositories/midi_input_repository.dart';
import 'midi_input_store.dart';

class MidiInputController {
  const MidiInputController(this.repository, {required this.store});

  final MidiInputRepository repository;
  final MidiInputStore store;

  void watch({
    required void Function(MidiEvent event) onEvent,
    required VoidCallback onStopped,
  }) {
    repository.watch(
      onStatus: (status) {
        final previousDevice = store.status.connected;

        if (previousDevice != null && previousDevice != status.connected) {
          onStopped();
        }

        store.status = status;

        store.failure = null;
      },
      onEvent: onEvent,
      onFailure: (failure) {
        store.failure = failure;

        failure.throwError();
      },
    );
  }

  void connect(MidiDeviceEntity device) => repository.connect(device);

  void disconnect() => repository.disconnect();

  void stopWatching() => repository.stopWatching();
}
