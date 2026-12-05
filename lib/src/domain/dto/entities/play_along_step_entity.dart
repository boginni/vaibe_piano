// One moment of a song to play: the notes struck together at `quarters`
// quarter notes from its start.
class PlayAlongStepEntity {
  const PlayAlongStepEntity({
    required this.quarters,
    required this.notes,
    Set<int>? right,
    Set<int>? left,
    this.fingers = const {},
  }) : right = right ?? notes,
       left = left ?? notes;

  final double quarters;
  final Set<int> notes;

  // The notes each hand plays. A part of one staff is either hand's, so its
  // notes are in both.
  final Set<int> right;
  final Set<int> left;

  // The finger for each note that has one ('1' thumb to '5' little finger).
  final Map<int, String> fingers;
}
