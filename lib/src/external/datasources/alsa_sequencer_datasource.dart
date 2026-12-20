import 'dart:ffi';

import 'package:ffi/ffi.dart';

import '../../domain/dto/entities/devices/midi_device_entity.dart';
import '../dto/models/alsa_sequencer_bindings_model.dart';
import '../dto/models/alsa_sequencer_event_model.dart';

class AlsaSequencerDatasource {
  const AlsaSequencerDatasource(this.bindings);

  final AlsaSequencerBindingsModel bindings;

  /// QUIRK: opened with `SND_SEQ_OPEN_INPUT` and `SND_SEQ_NONBLOCK`.
  Pointer<Void> openForInput() {
    final handle = calloc<Pointer<Void>>();
    final name = 'default'.toNativeUtf8();

    try {
      _checkResult(bindings.open(handle, name, 2, 1), 'snd_seq_open');

      final sequencer = handle.value;
      final clientName = 'Vaibe Piano'.toNativeUtf8();

      bindings.setClientName(sequencer, clientName);
      calloc.free(clientName);

      return sequencer;
    } finally {
      calloc
        ..free(handle)
        ..free(name);
    }
  }

  void close(Pointer<Void> sequencer) => bindings.close(sequencer);

  /// QUIRK: a writable application port (`SND_SEQ_PORT_CAP_WRITE`, `SUBS_WRITE`).
  ///
  /// It reads each of [sources], a `client:port`.
  void listenTo(Pointer<Void> sequencer, List<String> sources) {
    final portName = 'Input'.toNativeUtf8();
    final port = bindings.createSimplePort(
      sequencer,
      portName,
      1 << 1 | 1 << 6,
      1 << 1 | 1 << 20,
    );

    calloc.free(portName);
    _checkResult(port, 'snd_seq_create_simple_port');

    for (final source in sources) {
      final [client, sourcePort] = source.split(':').map(int.parse).toList();

      _checkResult(
        bindings.connectFrom(sequencer, port, client, sourcePort),
        'snd_seq_connect_from $source',
      );
    }
  }

  /// QUIRK: `pollfd`s waiting on `POLLIN`, 8 bytes each.
  Pointer<Uint8> pollDescriptors(Pointer<Void> sequencer) {
    final count = bindings.pollCount(sequencer, 1);
    final descriptors = calloc<Uint8>(8 * count);

    bindings.pollDescriptors(sequencer, descriptors, count, 1);

    return descriptors;
  }

  /// Waits up to [timeoutMs] for input; true when there is some.
  bool waitForInput(
    Pointer<Void> sequencer,
    Pointer<Uint8> descriptors,
    int timeoutMs,
  ) =>
      bindings.poll(descriptors, bindings.pollCount(sequencer, 1), timeoutMs) >
      0;

  /// QUIRK: reads without blocking; `-ENOSPC` lost some, `-EAGAIN` means none left.
  List<AlsaSequencerEventModel> readWaiting(Pointer<Void> sequencer) {
    final event = calloc<Pointer<Uint8>>();
    final events = <AlsaSequencerEventModel>[];

    try {
      while (true) {
        final result = bindings.eventInput(sequencer, event);

        if (result == -28) {
          continue;
        }

        if (result < 0) {
          return events;
        }

        events.add(_eventAt(event.value));
      }
    } finally {
      calloc.free(event);
    }
  }

  /// QUIRK: a `snd_seq_event_t` holds the type at byte 0.
  ///
  /// QUIRK: the data starts at 16: a note's channel, note and velocity;
  /// a controller's channel, its parameter at 20 and its value at 24.
  AlsaSequencerEventModel _eventAt(Pointer<Uint8> event) =>
      AlsaSequencerEventModel(
        type: event[0],
        channel: event[16],
        note: event[17],
        velocity: event[18],
        parameter: (event + 20).cast<Uint32>().value,
        value: (event + 24).cast<Int32>().value,
      );

  /// QUIRK: readable, exported ports of the sound cards, as `aconnect -i` lists.
  List<MidiDeviceEntity> listInputs() {
    final handle = calloc<Pointer<Void>>();
    final name = 'default'.toNativeUtf8();
    final clientInfo = calloc<Pointer<Void>>();
    final portInfo = calloc<Pointer<Void>>();

    try {
      _checkResult(bindings.open(handle, name, 2, 1), 'snd_seq_open');
      bindings.clientInfoMalloc(clientInfo);
      bindings.portInfoMalloc(portInfo);

      return _readablePorts(handle.value, clientInfo.value, portInfo.value);
    } finally {
      if (handle.value != nullptr) {
        bindings.close(handle.value);
      }

      if (clientInfo.value != nullptr) {
        bindings.clientInfoFree(clientInfo.value);
      }

      if (portInfo.value != nullptr) {
        bindings.portInfoFree(portInfo.value);
      }

      calloc
        ..free(handle)
        ..free(name)
        ..free(clientInfo)
        ..free(portInfo);
    }
  }

  List<MidiDeviceEntity> _readablePorts(
    Pointer<Void> sequencer,
    Pointer<Void> client,
    Pointer<Void> port,
  ) {
    final devices = <MidiDeviceEntity>[];

    bindings.clientInfoSetClient(client, -1);

    while (bindings.queryNextClient(sequencer, client) >= 0) {
      final clientId = bindings.clientInfoClient(client);

      final isSoftwareClient = bindings.clientInfoCard(client) < 0;
      final isOwnClient = clientId == bindings.clientId(sequencer);

      if (isSoftwareClient || isOwnClient) {
        continue;
      }

      final clientName = bindings.clientInfoName(client).toDartString();

      bindings.portInfoSetClient(port, clientId);
      bindings.portInfoSetPort(port, -1);

      while (bindings.queryNextPort(sequencer, port) >= 0) {
        final capability = bindings.portInfoCapability(port);
        const readable = 1 << 0 | 1 << 5;

        final isReadable = capability & readable == readable;
        final isPrivate = capability & 1 << 7 != 0;

        if (isReadable == false || isPrivate) {
          continue;
        }

        final portId = bindings.portInfoPort(port);

        devices.add(
          MidiDeviceEntity(
            id: '$clientId:$portId',
            name: portId == 0
                ? clientName
                : '$clientName (${bindings.portInfoName(port).toDartString()})',
          ),
        );
      }
    }

    return devices;
  }

  void _checkResult(int result, String call) {
    if (result < 0) {
      throw AlsaSequencerException(call, result);
    }
  }
}

class AlsaSequencerException implements Exception {
  const AlsaSequencerException(this.call, this.code);

  final String call;
  final int code;

  @override
  String toString() => 'AlsaSequencerException: $call returned $code';
}
