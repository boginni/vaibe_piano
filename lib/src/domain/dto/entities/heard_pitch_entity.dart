// What the microphone hears at a moment, for a tuner: the frequency, the
// nearest note and how far from it, in cents (-50 to 50).
class HeardPitchEntity {
  const HeardPitchEntity({
    required this.frequency,
    required this.note,
    required this.cents,
  });

  final double frequency;
  final int note;
  final double cents;
}
