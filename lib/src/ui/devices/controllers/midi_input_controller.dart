import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/midi_device_entity.dart';
import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/repositories/midi_input_repository.dart';
import 'midi_input_store.dart';

class MidiInputController {
  const MidiInputController(this.repository, {required this.store});

  final MidiInputRepository repository;
  final MidiInputStore store;

  // onStopped runs whenever the device that was playing goes away.
  void watch({
    required void Function(MidiEvent event) onEvent,
    required VoidCallback onStopped,
  }) {
    repository.watch(
      onStatus: (status) {
        final previous = store.state.status.connected;
        if (previous != null && previous != status.connected) {
          onStopped();
        }
        store.state = MidiInputStoreState.success(status);
      },
      onEvent: onEvent,
      onFailure: (failure) {
        store.state = MidiInputStoreState.failure(failure, store.state.status);
        failure.throwError();
      },
    );
  }

  void connect(MidiDeviceEntity device) => repository.connect(device);

  void disconnect() => repository.disconnect();

  void stopWatching() => repository.stopWatching();
}
