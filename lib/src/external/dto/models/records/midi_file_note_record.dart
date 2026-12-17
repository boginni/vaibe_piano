final class MidiFileNoteRecord {
  const MidiFileNoteRecord({
    required this.track,
    required this.channel,
    required this.key,
    required this.startTick,
    required this.endTick,
    required this.program,
  });

  final int track;
  final int channel;
  final int key;
  final int startTick;
  final int endTick;

  /// The channel's program when the note started.
  final int program;
}
