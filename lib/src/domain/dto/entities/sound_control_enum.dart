enum SoundControlEnum {
  volume(initial: 0.5),
  cutoff(initial: 1),
  resonance(max: 2),
  attack,
  chorus,
  delay,
  reverb(max: 2),
  modulation;

  const SoundControlEnum({this.initial = 0, this.max = 1});

  final double initial;
  final double max;

  static double volumeGain(double value) => 2 * value;
}
