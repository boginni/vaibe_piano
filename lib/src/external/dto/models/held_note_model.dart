import 'dart:math' as math;

final class HeldNoteModel {
  const HeldNoteModel({required this.start, required this.end});

  final double start;
  final double end;

  /// How much of the note was missing when it was let go, from 0 to 1; null
  /// when it was held long enough. Players lift to reach the next note, so one
  /// let go a little early is still held: by allowedLift quarter notes, and
  /// never more than half of it, as a staccato is.
  double? shareLetGoEarly({
    required double quarters,
    required double window,
    required double allowedLift,
  }) {
    final length = end - start;
    final neededLength =
        length - math.max(window, math.min(allowedLift, length / 2));

    if (neededLength <= 0 || quarters - start >= neededLength - 1e-6) {
      return null;
    }

    return (1 - (quarters - start) / neededLength).clamp(0, 1).toDouble();
  }
}
