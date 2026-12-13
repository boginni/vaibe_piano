/// What a press is worth by how far it is, in seconds, from the note's start:
/// in time, almost right up to the tolerance, or late while the note lasts.
final class PrecisionEntity {
  const PrecisionEntity({this.toleranceSeconds = 0.1});

  static const _inTime = 0.03;
  static const _almost = 0.8;
  static const _late = 0.4;

  final double toleranceSeconds;

  double credit(double off) => switch (off.abs()) {
    <= _inTime => 1,
    final off when off <= toleranceSeconds + 1e-6 => _almost,
    _ => _late,
  };
}
