/// QUIRK: no browser on iPhone or iPad has Web MIDI.
class MidiUnsupportedException implements Exception {
  const MidiUnsupportedException();

  @override
  String toString() => 'MidiUnsupportedException';
}
