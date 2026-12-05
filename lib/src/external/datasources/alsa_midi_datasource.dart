import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../domain/dto/entities/midi_device_entity.dart';
import '../../domain/dto/entities/midi_event.dart';
import '../dto/models/midi_device_model.dart';
import '../dto/models/midi_event_model.dart';
import 'midi_datasource.dart';

// The ALSA sequencer through the alsa-utils tools, so no native library is
// needed. Unlike the raw device nodes, which only one reader can hold,
// sequencer ports can be shared with other apps (Web MIDI, a DAW...).
class AlsaMidiDatasource implements MidiDatasource {
  const AlsaMidiDatasource();

  // Keeps the tools' output in the format the parsers expect.
  static const _environment = {'LC_ALL': 'C'};

  @override
  Future<List<MidiDeviceEntity>> listDevices() async {
    final result = await Process.run(
      'aconnect',
      ['-i'],
      environment: _environment,
    );
    if (result.exitCode != 0) {
      throw ProcessException(
        'aconnect',
        ['-i'],
        '${result.stderr}'.trim(),
        result.exitCode,
      );
    }
    return MidiDeviceModel.listFromAconnect(result.stdout as String);
  }

  // Cancelling kills aseqdump.
  @override
  Stream<MidiEvent> events(String deviceId) {
    Process? process;
    late final StreamController<MidiEvent> controller;

    Future<void> start() async {
      try {
        final started = process = await Process.start(
          'aseqdump',
          ['-p', deviceId],
          environment: _environment,
        );
        final stderr = started.stderr.transform(systemEncoding.decoder).join();
        started.stdout
            .transform(systemEncoding.decoder)
            .transform(const LineSplitter())
            .listen((line) {
              final event = MidiEventModel.fromAseqdumpLine(line);
              if (event != null) {
                controller.add(event);
              }
            });
        final exitCode = await started.exitCode;
        if (controller.isClosed) {
          return;
        }
        final message = (await stderr).trim();
        if (exitCode != 0 && message.isNotEmpty) {
          controller.addError(
            ProcessException('aseqdump', ['-p', deviceId], message, exitCode),
          );
        }
        await controller.close();
      } on ProcessException catch (e, s) {
        controller.addError(e, s);
        await controller.close();
      }
    }

    controller = StreamController<MidiEvent>(
      onListen: start,
      onCancel: () => process?.kill(),
    );
    return controller.stream;
  }
}
