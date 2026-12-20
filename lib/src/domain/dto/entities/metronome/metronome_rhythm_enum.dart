enum MetronomeRhythmEnum {
  beats(ticksPerBeat: 1),
  eighths(ticksPerBeat: 2),
  triplets(ticksPerBeat: 3),
  swing(ticksPerBeat: 3),
  sixteenths(ticksPerBeat: 4);

  const MetronomeRhythmEnum({required this.ticksPerBeat});

  final int ticksPerBeat;

  /// Returns whether [part] sounds: swing is a triplet without its middle.
  bool sounds(int part) => this != swing || part != 1;
}
