class MidiAccessDeniedException implements Exception {
  const MidiAccessDeniedException(this.reason);

  final Object reason;

  @override
  String toString() => 'MidiAccessDeniedException: $reason';
}
