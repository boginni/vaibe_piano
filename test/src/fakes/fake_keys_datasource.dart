import 'package:vaibe_piano/src/domain/dto/entities/devices/audio_output_target_enum.dart';
import 'package:vaibe_piano/src/external/datasources/soloud_keys_datasource.dart';

class FakeKeysDatasource implements SoloudKeysDatasource {
  final Map<String, FakeKeysChannel> channels = {};

  List<String> get calls => channel('input').calls;

  @override
  FakeKeysChannel channel(
    String name, {
    AudioOutputTargetEnum target = AudioOutputTargetEnum.mySound,
  }) => channels[name] ??= FakeKeysChannel();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class FakeKeysChannel implements SoloudKeysChannel {
  final List<String> calls = [];
  final List<double> volumes = [];

  @override
  Duration attackTime = Duration.zero;

  @override
  double releaseScale = 1;

  @override
  void play(int key, double volume) {
    calls.add('on $key');
    volumes.add(volume);
  }

  @override
  void release(int key) => calls.add('off $key');

  @override
  void setPitchBend(double semitones) => calls.add('bend $semitones');

  bool added = false;

  @override
  bool get reverbAdded => added;

  @override
  set reverbAdded(bool value) => added = value;

  @override
  void setReverbMix(double wet) => calls.add('reverb $wet');

  @override
  void setReverbRoom({required double size, required double damp}) =>
      calls.add('room ${size.toStringAsFixed(3)} ${damp.toStringAsFixed(2)}');

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      calls.add('${invocation.memberName}');
}
