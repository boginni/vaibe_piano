import 'piano_key_entity.dart';

final class PianoSpanEntity {
  const PianoSpanEntity(this.lowest, this.highest);

  static const full = PianoSpanEntity(
    PianoKeyEntity.lowest,
    PianoKeyEntity.highest,
  );

  static const middleC = 60;

  factory PianoSpanEntity.around(int note, {required int whites}) {
    final whiteKeys = PianoKeyEntity.whiteNotes;
    final count = whites.clamp(1, whiteKeys.length);
    final centerIndex = whiteKeys.indexOf(PianoKeyEntity(note).whiteAtOrBelow);
    final firstIndex = (centerIndex - count ~/ 2).clamp(
      0,
      whiteKeys.length - count,
    );

    return PianoSpanEntity(
      whiteKeys[firstIndex],
      whiteKeys[firstIndex + count - 1],
    );
  }

  final int lowest;
  final int highest;

  bool get isFull => lowest == full.lowest && highest == full.highest;

  int get whiteCount => PianoKeyEntity.whiteNotes.where(contains).length;

  List<int> get whiteNotes =>
      PianoKeyEntity.whiteNotes.where(contains).toList();

  bool contains(int note) => note >= lowest && note <= highest;

  /// Returns the span moved by [whites] white keys, left when negative.
  PianoSpanEntity movedBy(int whites) {
    final whiteKeys = PianoKeyEntity.whiteNotes;
    final count = whiteCount;
    final firstIndex = (whiteKeys.indexOf(lowest) + whites).clamp(
      0,
      whiteKeys.length - count,
    );

    return PianoSpanEntity(
      whiteKeys[firstIndex],
      whiteKeys[firstIndex + count - 1],
    );
  }

  PianoSpanEntity following(Iterable<int> notes) {
    final onPiano = notes
        .where((note) => PianoKeyEntity(note).isOnPiano)
        .toList();

    final isAlreadyInSight = onPiano.isEmpty || onPiano.every(contains);

    if (isAlreadyInSight) {
      return this;
    }

    final lowestNote = onPiano.reduce((a, b) => a < b ? a : b);
    final highestNote = onPiano.reduce((a, b) => a > b ? a : b);
    final whiteKeys = PianoKeyEntity.whiteNotes;
    final count = whiteCount;
    final lowestIndex = whiteKeys.indexOf(
      PianoKeyEntity(lowestNote).whiteAtOrBelow,
    );
    final highestIndex = whiteKeys.indexOf(
      PianoKeyEntity(highestNote).whiteAtOrAbove,
    );

    if (highestIndex - lowestIndex + 1 > count) {
      return PianoSpanEntity.around(
        (lowestNote + highestNote) ~/ 2,
        whites: count,
      );
    }

    final firstIndex = whiteKeys.indexOf(lowest);
    final movedFirstIndex = lowestNote < lowest
        ? lowestIndex
        : highestIndex - count + 1;

    return movedBy(movedFirstIndex - firstIndex);
  }

  @override
  bool operator ==(Object other) =>
      other is PianoSpanEntity &&
      other.lowest == lowest &&
      other.highest == highest;

  @override
  int get hashCode => Object.hash(lowest, highest);
}
