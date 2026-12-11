class HeardPitchEntity {
  const HeardPitchEntity({
    required this.frequency,
    required this.note,
    required this.cents,
    this.strength = 1,
  });

  final double frequency;
  final int note;
  final double cents;

  // How strong it was beside the others heard with it, 1 the strongest.
  final double strength;
}
