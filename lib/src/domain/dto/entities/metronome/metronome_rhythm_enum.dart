// What is heard between the beats.
enum MetronomeRhythmEnum {
  beats(ticksPerBeat: 1),
  eighths(ticksPerBeat: 2),
  triplets(ticksPerBeat: 3),
  swing(ticksPerBeat: 3),
  sixteenths(ticksPerBeat: 4);

  const MetronomeRhythmEnum({required this.ticksPerBeat});

  final int ticksPerBeat;

  // Swing is a triplet without its middle note.
  bool sounds(int part) => this != swing || part != 1;
}
