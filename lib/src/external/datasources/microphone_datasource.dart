import 'dart:typed_data';

import 'package:record/record.dart';

class MicrophoneDatasource {
  const MicrophoneDatasource(this._recorder, {this.sampleRate = 44100});

  final AudioRecorder _recorder;
  final int sampleRate;

  Future<bool> hasPermission() => _recorder.hasPermission();

  Future<List<InputDevice>> list() => _recorder.listInputDevices();

  Future<Stream<Uint8List>> start({String? id, String? label}) =>
      _recorder.startStream(
        RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: sampleRate,
          numChannels: 1,
          device: id == null ? null : InputDevice(id: id, label: label ?? id),
        ),
      );

  Future<void> stop() => _recorder.stop();
}
