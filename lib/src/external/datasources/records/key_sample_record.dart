import 'dart:typed_data';

class KeySampleRecord {
  const KeySampleRecord(this.wav, {this.loopStart, this.release});

  final Uint8List wav;

  final int? loopStart;

  final Duration? release;
}
