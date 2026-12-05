import 'dart:async';
import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

import '../../domain/dto/entities/midi_device_entity.dart';
import '../../domain/dto/entities/midi_event.dart';
import '../dto/models/midi_event_model.dart';
import 'midi_datasource.dart';

// Windows' own MIDI input (WinMM) through FFI, so no native plugin is needed.
// A device is its index in WinMM's list, which shifts as devices come and
// go: the id carries the name too, so another device at that index is
// another device.
class WinMmMidiDatasource implements MidiDatasource {
  WinMmMidiDatasource();

  @override
  Future<List<MidiDeviceEntity>> listDevices() async {
    final caps = calloc<MIDIINCAPS>();
    try {
      return [
        for (var i = 0; i < midiInGetNumDevs(); i++)
          if (midiInGetDevCaps(i, caps, sizeOf<MIDIINCAPS>()) ==
              MMSYSERR_NOERROR)
            MidiDeviceEntity(
              id: '$i:${caps.ref.szPname}',
              name: caps.ref.szPname,
            ),
      ];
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
      // WinMM calls back on its own thread: a listener posts each message to
      // this isolate.
      final listener = callback = NativeCallable<MIDIINPROC>.listener((
        int device,
        int message,
        int instance,
        int data,
        int time,
      ) {
        if (message == MM_MIM_DATA) {
          final event = MidiEventModel.fromShortMessage(data);
          if (event != null) {
            controller.add(event);
          }
        }
      });
      final opened = calloc<IntPtr>();
      try {
        final index = int.parse(deviceId.split(':').first);
        _check(
          midiInOpen(
            opened,
            index,
            listener.nativeFunction.address,
            0,
            CALLBACK_FUNCTION,
          ),
          'midiInOpen',
        );
        handle = opened.value;
        _check(midiInStart(handle), 'midiInStart');
      } catch (e, s) {
        controller.addError(e, s);
        unawaited(controller.close());
      } finally {
        calloc.free(opened);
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

  static void _check(int result, String call) {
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
