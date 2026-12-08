import 'dart:typed_data';

import 'package:record/record.dart';

// A microphone (the default one without an id) as 16-bit mono PCM. On Linux the record plugin
// reads it through parecord (PulseAudio or PipeWire).
class MicrophoneDatasource {
  MicrophoneDatasource(this._recorder);

  static const sampleRate = 44100;

  final AudioRecorder _recorder;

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
