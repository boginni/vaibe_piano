enum PianoControl {
  // Normal level at 0.5; the upper half boosts beyond it.
  volume(initial: 0.5),
  cutoff(initial: 1),
  resonance,
  attack,
  chorus,
  delay,
  reverb,
  modulation;

  const PianoControl({this.initial = 0});

  final double initial;

  static double volumeGain(double value) => 2 * value;
}
