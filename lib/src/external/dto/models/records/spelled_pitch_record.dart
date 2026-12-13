final class SpelledPitchRecord {
  const SpelledPitchRecord({
    required this.diatonic,
    required this.alter,
  });

  final int diatonic;
  final int alter;

  @override
  bool operator ==(Object other) =>
      other is SpelledPitchRecord &&
      other.diatonic == diatonic &&
      other.alter == alter;

  @override
  int get hashCode => Object.hash(diatonic, alter);
}
