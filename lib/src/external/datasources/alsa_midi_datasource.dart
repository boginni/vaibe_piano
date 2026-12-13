import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../domain/dto/entities/midi_event.dart';
import '../dto/models/midi_device_model.dart';
import '../dto/models/midi_event_model.dart';
import 'midi_datasource.dart';

class AlsaMidiDatasource implements MidiDatasource {
  const AlsaMidiDatasource({this.environment = const {'LC_ALL': 'C'}});

  final Map<String, String> environment;

  @override
  Future<List<MidiDeviceEntity>> listDevices() async {
    final result = await Process.run(
      'aconnect',
      ['-i'],
      environment: environment,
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

  /// Polling with aconnect forks the app every few seconds, and a fork of a
  /// process holding a SoundFont's samples stalls the audio thread long
  /// enough to be heard on a held note. The sequencer's announce port
  /// (System:Announce, 0:1) says when a client or port comes or goes instead.
  @override
  Stream<void> deviceChanges() {
    Process? process;
    late final StreamController<void> controller;

    Future<void> start() async {
      try {
        final startedProcess = process = await Process.start(
          'aseqdump',
          ['-p', '0:1'],
          environment: environment,
        );

        unawaited(startedProcess.stderr.drain<void>());
        await startedProcess.stdout
            .transform(systemEncoding.decoder)
            .transform(const LineSplitter())
            .where(MidiDeviceModel.isDeviceChange)
            .forEach((_) => controller.add(null));

        await startedProcess.exitCode;
      } on ProcessException catch (e, s) {
        controller.addError(e, s);
      }

      if (!controller.isClosed) {
        await controller.close();
      }
    }

    controller = StreamController<void>(
      onListen: start,
      onCancel: () => process?.kill(),
    );

    return controller.stream;
  }

  @override
  Stream<MidiEvent> events(String deviceId) {
    Process? process;
    late final StreamController<MidiEvent> controller;

    Future<void> start() async {
      try {
        final startedProcess = process = await Process.start(
          'aseqdump',
          ['-p', deviceId],
          environment: environment,
        );
        final stderr = startedProcess.stderr
            .transform(systemEncoding.decoder)
            .join();

        startedProcess.stdout
            .transform(systemEncoding.decoder)
            .transform(const LineSplitter())
            .listen((line) {
              final event = MidiEventModel.fromAseqdumpLine(line).event;

              if (event != null) {
                controller.add(event);
              }
            });

        final exitCode = await startedProcess.exitCode;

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
