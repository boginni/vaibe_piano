import 'dart:math';

/// How fast each note's effect moves, a setting: all at one pace, or each at
/// its pitch's, low notes slow and high ones quick, each key in its own phase.
enum NoteEffectPaceEnum {
  together,
  pitch;

  /// How much faster than middle C's the note's effect moves: twice an
  /// octave and a half up.
  double rateOf(int note) => switch (this) {
    together => 1,
    pitch => pow(2, (note - 60) / 18).toDouble(),
  };

  /// 0 to 1, where the note's effect starts its cycles: neighbours far apart
  /// by the pitch, a step apart together.
  double seedOf(int note) => switch (this) {
    together => note / 127,
    pitch => (note * 0.6180339887) % 1,
  };
}
