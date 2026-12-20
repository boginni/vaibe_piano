import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../domain/dto/entities/midi_event.dart';
import '../../domain/dto/entities/devices/midi_input_status_entity.dart';
import '../../domain/failures/midi_input_failure.dart';
import '../../domain/repositories/midi_input_repository.dart';
import '../datasources/midi_access_denied_exception.dart';
import '../datasources/midi_unsupported_exception.dart';
import '../datasources/midi_datasource.dart';
import '../datasources/midi_device_scan_datasource.dart';
import '../stores/midi_connection_store.dart';

class MidiInputRepositoryImpl implements MidiInputRepository {
  const MidiInputRepositoryImpl(
    this.midi,
    this.deviceScan, {
    required this.store,
  });

  final MidiDatasource midi;
  final MidiDeviceScanDatasource deviceScan;
  final MidiConnectionStore store;

  @override
  void watch({
    required void Function(MidiInputStatusEntity status) onStatus,
    required void Function(MidiEvent event) onEvent,
    required void Function(Failure failure) onFailure,
  }) {
    stopWatching();

    store
      ..onStatus = onStatus
      ..onEvent = onEvent
      ..onFailure = onFailure;

    deviceScan.start(
      onDevices: (foundDevices) {
        var hasChanged = !listEquals(foundDevices, store.devices);

        store.devices = foundDevices;

        final connectedDevice = store.connected;

        final isConnectionLost =
            connectedDevice != null &&
            foundDevices.contains(connectedDevice) == false;

        if (isConnectionLost) {
          store.dropConnection();
          hasChanged = true;
        }

        final canConnectByItself =
            store.connected == null && store.shouldConnectByItself;

        if (canConnectByItself && foundDevices.isNotEmpty) {
          connect(foundDevices.first);
        } else if (hasChanged) {
          store.tellStatus();
        }
      },
      onError: (e, s) => onFailure(switch (e) {
        MidiUnsupportedException() => MidiUnsupportedFailure(e, s),
        MidiAccessDeniedException() => MidiAccessDeniedFailure(e, s),
        _ => MidiDevicesUnavailableFailure(e, s),
      }),
    );
  }

  @override
  void connect(MidiDeviceEntity device) {
    store
      ..dropConnection()
      ..shouldConnectByItself = true
      ..connected = device
      ..events = midi
          .events(device.id)
          .listen(
            (event) => store.onEvent?.call(event),
            onError: (Object error, StackTrace stackTrace) {
              store
                ..shouldConnectByItself = false
                ..dropConnection()
                ..tellStatus()
                ..onFailure?.call(MidiDeviceFailure(device, error, stackTrace));
            },
            onDone: () => store
              ..dropConnection()
              ..tellStatus(),
            cancelOnError: true,
          )
      ..tellStatus();
  }

  @override
  void disconnect() => store
    ..shouldConnectByItself = false
    ..dropConnection()
    ..tellStatus();

  @override
  void stopWatching() {
    deviceScan.stop();
    store
      ..dropConnection()
      ..onStatus = null
      ..onEvent = null
      ..onFailure = null;
  }
}
