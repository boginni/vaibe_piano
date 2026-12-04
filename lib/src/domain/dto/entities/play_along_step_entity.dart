// One moment of a song to play: the notes struck together at `quarters`
// quarter notes from its start.
class PlayAlongStepEntity {
  const PlayAlongStepEntity({required this.quarters, required this.notes});

  final double quarters;
  final Set<int> notes;
}
