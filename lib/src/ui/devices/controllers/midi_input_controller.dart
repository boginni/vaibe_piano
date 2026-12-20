import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../../domain/dto/entities/devices/midi_input_status_entity.dart';
import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/repositories/midi_input_repository.dart';
import 'midi_input_store.dart';

class MidiInputController {
  const MidiInputController(this.repository, {required this.store});

  final MidiInputRepository repository;
  final MidiInputStore store;

  Future<void> watch({
    required void Function(MidiEvent event) onEvent,
    required VoidCallback onStopped,
  }) async {
    await stopWatching();
    store
      ..events = repository.watchEvents().listen(onEvent)
      ..statuses = repository.watchStatus().listen(
        (statusResult) => _showStatus(statusResult, onStopped: onStopped),
      );
  }

  void _showStatus(
    Result<MidiInputStatusEntity> statusResult, {
    required VoidCallback onStopped,
  }) {
    if (statusResult.isFailure) {
      store.failure = statusResult.failure;
      statusResult.failure.throwError();
    }

    final status = statusResult.success;
    final previousDevice = store.status.connected;

    if (previousDevice != null && previousDevice != status.connected) {
      onStopped();
    }

    store
      ..status = status
      ..failure = null;
  }

  Future<void> connect(MidiDeviceEntity device) async {
    final connectResult = await repository.connect(device);

    if (connectResult.isFailure) {
      store.failure = connectResult.failure;
      connectResult.failure.throwError();
    }
  }

  Future<void> disconnect() async {
    final disconnectResult = await repository.disconnect();

    if (disconnectResult.isFailure) {
      store.failure = disconnectResult.failure;
      disconnectResult.failure.throwError();
    }
  }

  Future<void> stopWatching() async {
    await store.events?.cancel();
    await store.statuses?.cancel();
    store
      ..events = null
      ..statuses = null;
  }
}
