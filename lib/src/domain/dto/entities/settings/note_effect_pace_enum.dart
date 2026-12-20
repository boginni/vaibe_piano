import 'dart:math';

enum NoteEffectPaceEnum {
  together,
  pitch;

  /// Returns how much faster than middle C's the [note]'s effect moves.
  double rateOf(int note) => switch (this) {
    together => 1,
    pitch => pow(2, (note - 60) / 18).toDouble(),
  };

  /// Returns where, from 0 to 1, the [note]'s effect starts its cycle.
  double seedOf(int note) => switch (this) {
    together => note / 127,
    pitch => (note * 0.6180339887) % 1,
  };
}
