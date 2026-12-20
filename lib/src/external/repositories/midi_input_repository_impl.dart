import 'dart:async';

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
  Stream<Result<MidiInputStatusEntity>> watchStatus() {
    store.statuses.onListen = () => deviceScan.start(
      onDevices: (foundDevices) {
        var hasChanged = !listEquals(foundDevices, store.devices);

        store.devices = foundDevices;

        final connectedDevice = store.connected;

        final isConnectionLost =
            connectedDevice != null &&
            foundDevices.contains(connectedDevice) == false;

        if (isConnectionLost) {
          unawaited(store.connection?.cancel());
          store
            ..connection = null
            ..connected = null;
          hasChanged = true;
        }

        final canConnectByItself =
            store.connected == null && store.shouldConnectByItself;

        if (canConnectByItself && foundDevices.isNotEmpty) {
          unawaited(
            connect(foundDevices.first).then((connectResult) {
              if (connectResult.isFailure) {
                store.statuses.add(Result.failure(connectResult.failure));
              }
            }),
          );
        } else if (hasChanged) {
          store.statuses.add(Result.success(store.status));
        }
      },
      onError: (e, s) => store.statuses.add(
        Result.failure(switch (e) {
          MidiUnsupportedException() => MidiUnsupportedFailure(e, s),
          MidiAccessDeniedException() => MidiAccessDeniedFailure(e, s),
          _ => MidiDevicesUnavailableFailure(e, s),
        }),
      ),
    );
    store.statuses.onCancel = () {
      deviceScan.stop();
      unawaited(store.connection?.cancel());
      store
        ..connection = null
        ..connected = null;
    };

    return store.statuses.stream;
  }

  @override
  Stream<MidiEvent> watchEvents() => store.events.stream;

  @override
  Future<Result<void>> connect(MidiDeviceEntity device) async {
    try {
      unawaited(store.connection?.cancel());
      store
        ..shouldConnectByItself = true
        ..connected = device
        ..connection = midi
            .events(device.id)
            .listen(
              store.events.add,
              onError: (Object error, StackTrace stackTrace) {
                store
                  ..shouldConnectByItself = false
                  ..connection = null
                  ..connected = null
                  ..statuses.add(Result.success(store.status))
                  ..statuses.add(
                    Result.failure(
                      MidiDeviceFailure(device, error, stackTrace),
                    ),
                  );
              },
              onDone: () {
                store
                  ..connection = null
                  ..connected = null
                  ..statuses.add(Result.success(store.status));
              },
              cancelOnError: true,
            )
        ..statuses.add(Result.success(store.status));

      return const Result.success();
    } catch (e, s) {
      return Result.failure(MidiDeviceFailure(device, e, s));
    }
  }

  @override
  Future<Result<void>> disconnect() async {
    unawaited(store.connection?.cancel());
    store
      ..shouldConnectByItself = false
      ..connection = null
      ..connected = null
      ..statuses.add(Result.success(store.status));

    return const Result.success();
  }
}
