import 'package:vaibe_piano/src/external/datasources/soloud_keys_datasource.dart';

class FakeKeysDatasource implements SoloudKeysDatasource {
  final Map<String, FakeKeysChannel> channels = {};

  // The input channel's calls.
  List<String> get calls => channel('input').calls;

  @override
  FakeKeysChannel channel(String name) => channels[name] ??= FakeKeysChannel();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class FakeKeysChannel implements SoloudKeysChannel {
  final List<String> calls = [];

  @override
  Duration attackTime = Duration.zero;

  @override
  void play(int key, double volume) => calls.add('on $key');

  @override
  void release(int key) => calls.add('off $key');

  @override
  void setPitchBend(double semitones) => calls.add('bend $semitones');

  @override
  void setReverbMix(double wet) => calls.add('reverb $wet');

  @override
  void setReverbRoom({required double size, required double damp}) =>
      calls.add('room ${size.toStringAsFixed(3)} ${damp.toStringAsFixed(2)}');

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      calls.add('${invocation.memberName}');
}
