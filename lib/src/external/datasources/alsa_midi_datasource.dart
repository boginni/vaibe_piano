import 'dart:async';
import 'dart:isolate';

import '../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../domain/dto/entities/midi_event.dart';
import '../dto/models/midi_event_model.dart';
import '../dto/models/alsa_sequencer_bindings_model.dart';
import 'alsa_sequencer_datasource.dart';
import 'alsa_sequencer_reader.dart';
import 'midi_datasource.dart';

/// MIDI on Linux, from the ALSA sequencer: the messages as bytes, as WinMM
/// gives them, with their channel, and the devices from its announce port
/// (System:Announce, 0:1), never polled.
class AlsaMidiDatasource implements MidiDatasource {
  const AlsaMidiDatasource(this.loadBindings);

  /// Called when MIDI is first used, so a computer without `libasound` gets
  /// a failure to list the devices, not a crash on start.
  final AlsaSequencerBindingsModel Function() loadBindings;

  @override
  Future<List<MidiDeviceEntity>> listDevices() async =>
      AlsaSequencerDatasource(loadBindings()).listInputs();

  @override
  Stream<void> deviceChanges() => _readInIsolate(
    const AlsaSequencerReader(sources: ['0:1'], announce: true),
  ).map((_) {});

  @override
  Stream<MidiEvent> events(String deviceId) =>
      _readInIsolate(AlsaSequencerReader(sources: [deviceId]))
          .map(
            (message) => MidiEventModel.fromShortMessage(message as int).event,
          )
          .where((event) => event != null)
          .cast<MidiEvent>();

  Stream<Object> _readInIsolate(AlsaSequencerReader reader) {
    final messages = ReceivePort();

    SendPort? stop;

    late final StreamController<Object> controller;

    Future<void> start() async {
      try {
        await Isolate.spawn(
          reader.read,
          messages.sendPort,
          onExit: messages.sendPort,
        );
      } catch (e, s) {
        controller.addError(e, s);
        await controller.close();
        messages.close();

        return;
      }

      messages.listen((message) {
        switch (message) {
          case final SendPort port:
            stop = port;
          case final Exception error:
            controller.addError(error);
          case null:
            messages.close();
            unawaited(controller.close());
          case final Object event:
            controller.add(event);
        }
      });
    }

    controller = StreamController<Object>(
      onListen: start,
      onCancel: () => stop?.send(null),
    );

    return controller.stream;
  }
}
