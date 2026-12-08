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

  final Set<int> right;
  final Set<int> left;

  final Map<int, String> fingers;
}
