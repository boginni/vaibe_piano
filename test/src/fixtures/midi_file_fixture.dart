import 'dart:convert';
import 'dart:typed_data';

/// A Standard MIDI File, format 1, one track per list of events. Each event
/// is its delta time in ticks followed by its bytes.
Uint8List midiFileFixture(
  List<List<List<int>>> tracks, {
  int ticksPerQuarter = 480,
}) {
  final bytes = BytesBuilder()
    ..add(ascii.encode('MThd'))
    ..add(_uint32(6))
    ..add(_uint16(1))
    ..add(_uint16(tracks.length))
    ..add(_uint16(ticksPerQuarter));

  for (final events in tracks) {
    final body = BytesBuilder();

    for (final event in [
      ...events,
      [0, 0xFF, 0x2F, 0],
    ]) {
      body
        ..add(_variableLength(event.first))
        ..add(event.sublist(1));
    }

    final content = body.takeBytes();

    bytes
      ..add(ascii.encode('MTrk'))
      ..add(_uint32(content.length))
      ..add(content);
  }

  return bytes.takeBytes();
}

List<int> midiTextFixture(int delta, int type, String text) => [
  delta,
  0xFF,
  type,
  text.length,
  ...ascii.encode(text),
];

List<int> _uint32(int value) =>
    (ByteData(4)..setUint32(0, value)).buffer.asUint8List();

List<int> _uint16(int value) =>
    (ByteData(2)..setUint16(0, value)).buffer.asUint8List();

List<int> _variableLength(int value) {
  final groups = [value & 0x7F];

  for (var rest = value >> 7; rest > 0; rest >>= 7) {
    groups.insert(0, (rest & 0x7F) | 0x80);
  }

  return groups;
}
