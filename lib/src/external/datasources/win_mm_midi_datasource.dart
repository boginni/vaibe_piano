import 'dart:async';
import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

import '../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../domain/dto/entities/midi_event.dart';
import '../dto/models/midi_event_model.dart';
import 'midi_datasource.dart';

class WinMmMidiDatasource implements MidiDatasource {
  WinMmMidiDatasource();

  @override
  Stream<void>? deviceChanges() => null;

  @override
  Future<List<MidiDeviceEntity>> listDevices() async {
    final caps = calloc<MIDIINCAPS>();

    try {
      final devices = <MidiDeviceEntity>[];

      for (var i = 0; i < midiInGetNumDevs(); i++) {
        final isListed =
            midiInGetDevCaps(i, caps, sizeOf<MIDIINCAPS>()) == MMSYSERR_NOERROR;

        if (isListed) {
          devices.add(
            MidiDeviceEntity(
              id: '$i:${caps.ref.szPname}',
              name: caps.ref.szPname,
            ),
          );
        }
      }

      return devices;
    } finally {
      calloc.free(caps);
    }
  }

  @override
  Stream<MidiEvent> events(String deviceId) {
    NativeCallable<MIDIINPROC>? callback;

    var handle = 0;

    late final StreamController<MidiEvent> controller;

    void open() {
      final listener = callback = NativeCallable<MIDIINPROC>.listener((
        int device,
        int message,
        int instance,
        int shortMessage,
        int time,
      ) {
        if (message == MM_MIM_DATA) {
          final event = MidiEventModel.fromShortMessage(shortMessage).event;

          if (event != null) {
            controller.add(event);
          }
        }
      });

      final openedHandle = calloc<IntPtr>();

      try {
        final index = int.parse(deviceId.split(':').first);

        _checkResult(
          midiInOpen(
            openedHandle,
            index,
            listener.nativeFunction.address,
            0,
            CALLBACK_FUNCTION,
          ),
          'midiInOpen',
        );

        handle = openedHandle.value;

        _checkResult(midiInStart(handle), 'midiInStart');
      } catch (e, s) {
        controller.addError(e, s);
        unawaited(controller.close());
      } finally {
        calloc.free(openedHandle);
      }
    }

    void close() {
      if (handle != 0) {
        midiInStop(handle);
        midiInReset(handle);
        midiInClose(handle);
        handle = 0;
      }

      callback?.close();
      callback = null;
    }

    controller = StreamController<MidiEvent>(onListen: open, onCancel: close);

    return controller.stream;
  }

  static void _checkResult(int result, String call) {
    if (result != MMSYSERR_NOERROR) {
      throw WinMmException(call, result);
    }
  }
}

class WinMmException implements Exception {
  const WinMmException(this.call, this.code);

  final String call;
  final int code;

  @override
  String toString() => 'WinMmException: $call returned $code';
}
