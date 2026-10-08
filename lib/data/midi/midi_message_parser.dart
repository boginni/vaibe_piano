import '../../domain/entities/midi_event.dart';

/// Decodes a raw MIDI byte stream. Stateful, because messages can be split
/// across chunks and devices may omit repeated status bytes (running status).
class MidiMessageParser {
  static const int _sustainController = 64;

  int _status = 0;
  final List<int> _data = [];

  List<MidiEvent> parse(List<int> bytes) {
    final events = <MidiEvent>[];
    for (final byte in bytes) {
      // Real-time bytes (clock, active sensing) may appear mid-message.
      if (byte >= 0xF8) continue;

      if (byte >= 0x80) {
        // System common messages cancel running status; we skip their data.
        _status = byte >= 0xF0 ? 0 : byte;
        _data.clear();
        continue;
      }

      if (_status == 0) continue;
      _data.add(byte);
      if (_data.length < _dataLength(_status)) continue;

      final event = _decode(_status, _data);
      if (event != null) events.add(event);
      _data.clear();
    }
    return events;
  }

  int _dataLength(int status) => switch (status & 0xF0) {
    0xC0 || 0xD0 => 1,
    _ => 2,
  };

  MidiEvent? _decode(int status, List<int> data) {
    switch (status & 0xF0) {
      case 0x90:
        // Note on with zero velocity is how many keyboards send note off.
        return data[1] == 0 ? NoteOff(data[0]) : NoteOn(data[0], data[1] / 127);
      case 0x80:
        return NoteOff(data[0]);
      case 0xB0 when data[0] == _sustainController:
        return SustainPedal(pressed: data[1] >= 64);
    }
    return null;
  }
}
