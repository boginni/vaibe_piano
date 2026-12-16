/// The browser has no Web MIDI at all: none has on iPhone and iPad, where
/// every browser is Safari's engine.
class MidiUnsupportedException implements Exception {
  const MidiUnsupportedException();

  @override
  String toString() => 'MidiUnsupportedException';
}
