enum SoundControlEnum {
  volume(initial: 0.5),
  velocity(initial: 1),
  cutoff(initial: 1),
  resonance(max: 2),
  attack,
  release(initial: 1, max: 2),
  chorus,
  delay,
  reverb(max: 2),
  modulation;

  const SoundControlEnum({this.initial = 0, this.max = 1});

  final double initial;
  final double max;

  static double volumeGain(double volume) => 2 * volume;
}
