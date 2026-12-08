enum SoundControlEnum {
  // Normal level at 0.5; the upper half boosts beyond it.
  volume(initial: 0.5),
  cutoff(initial: 1),
  // Past 1 (100%) up to 2: the sharper peaks and the huge halls some
  // organs need.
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
