import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import '../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../domain/dto/entities/midi_event.dart';
import '../dto/models/midi_event_model.dart';
import 'midi_access_denied_exception.dart';
import 'midi_datasource.dart';
import 'midi_unsupported_exception.dart';

/// The browser's Web MIDI. Access is asked each time: the browser asks the
/// player once and remembers the answer. A message is packed as WinMM packs
/// a short one, status first, so both are read alike.
class WebMidiDatasource implements MidiDatasource {
  const WebMidiDatasource();

  @override
  Future<List<MidiDeviceEntity>> listDevices() async {
    final inputs = await _connectedInputs();

    return [
      for (final input in inputs)
        MidiDeviceEntity(id: input.id, name: input.name ?? input.id),
    ];
  }

  @override
  Stream<MidiEvent> events(String deviceId) {
    web.MIDIInput? input;
    late final StreamController<MidiEvent> controller;

    final onMessage = (web.MIDIMessageEvent message) {
      final bytes = message.data?.toDart;

      if (bytes == null || bytes.isEmpty) {
        return;
      }

      final packed =
          bytes[0] |
          (bytes.length > 1 ? bytes[1] << 8 : 0) |
          (bytes.length > 2 ? bytes[2] << 16 : 0);
      final event = MidiEventModel.fromShortMessage(packed).event;

      if (event != null) {
        controller.add(event);
      }
    }.toJS;

    Future<void> open() async {
      try {
        final inputs = await _connectedInputs();
        final foundInput = inputs
            .where((each) => each.id == deviceId)
            .firstOrNull;

        if (foundInput == null) {
          controller.addError(StateError('No MIDI input $deviceId'));
          await controller.close();

          return;
        }

        input = foundInput..addEventListener('midimessage', onMessage);
      } catch (e, s) {
        controller.addError(e, s);
        await controller.close();
      }
    }

    controller = StreamController<MidiEvent>(
      onListen: open,
      onCancel: () => input?.removeEventListener('midimessage', onMessage),
    );

    return controller.stream;
  }

  @override
  Stream<void>? deviceChanges() {
    web.MIDIAccess? access;
    late final StreamController<void> controller;

    final onChange = (web.Event _) {
      controller.add(null);
    }.toJS;

    Future<void> start() async {
      try {
        access = (await _requestedAccess())
          ..addEventListener('statechange', onChange);
      } catch (e, s) {
        controller.addError(e, s);
        await controller.close();
      }
    }

    controller = StreamController<void>(
      onListen: start,
      onCancel: () => access?.removeEventListener('statechange', onChange),
    );

    return controller.stream;
  }

  static Future<web.MIDIAccess> _requestedAccess() async {
    if (web.window.navigator.has('requestMIDIAccess') == false) {
      throw const MidiUnsupportedException();
    }

    try {
      return await web.window.navigator.requestMIDIAccess().toDart;
    } catch (e) {
      throw MidiAccessDeniedException(e);
    }
  }

  static Future<List<web.MIDIInput>> _connectedInputs() async {
    final access = await _requestedAccess();
    final inputs = <web.MIDIInput>[];

    access.inputs.callMethod<JSAny?>(
      'forEach'.toJS,
      (web.MIDIInput input) {
        if (input.state == 'connected') {
          inputs.add(input);
        }
      }.toJS,
    );

    return inputs;
  }
}
