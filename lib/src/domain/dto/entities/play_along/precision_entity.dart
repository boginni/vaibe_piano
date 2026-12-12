// How closely a note must follow its time, in seconds: it counts in full up
// to the tolerance, then less and less until the window, past which it isn't
// that note at all.
final class PrecisionEntity {
  const PrecisionEntity({this.tolerance = 0.1});

  static const _fade = 0.1;

  final double tolerance;

  double get window => tolerance + _fade;

  double credit(double off) =>
      (1 - (off.abs() - tolerance) / _fade).clamp(0, 1).toDouble();
}
