/// A continuous setting of the piano sound, from 0.0 to 1.0.
enum PianoControl {
  /// Normal level at 0.5; the upper half boosts beyond it.
  volume(initial: 0.5),

  /// How bright the tone is; fully open at 1.0.
  cutoff(initial: 1),
  resonance,

  /// How slowly a struck note swells in.
  attack,
  chorus,
  delay,
  reverb,

  /// Vibrato depth, the modulation wheel.
  modulation;

  const PianoControl({this.initial = 0});

  /// The value before the player touches anything.
  final double initial;

  /// Loudness multiplier for a [volume] setting: 1.0 at its initial value,
  /// up to 2.0 at the top.
  static double volumeGain(double value) => 2 * value;
}
