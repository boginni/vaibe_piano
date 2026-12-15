/// The system or the browser would not let the app read MIDI devices, as a
/// browser does until the player allows it.
class MidiAccessDeniedException implements Exception {
  const MidiAccessDeniedException(this.reason);

  final Object reason;

  @override
  String toString() => 'MidiAccessDeniedException: $reason';
}
