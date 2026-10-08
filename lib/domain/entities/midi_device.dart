/// A MIDI input port the app can listen to.
class MidiDevice {
  const MidiDevice({required this.id, required this.name});

  /// Stable identifier of the port, opaque to the domain layer.
  final String id;
  final String name;

  @override
  bool operator ==(Object other) => other is MidiDevice && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
