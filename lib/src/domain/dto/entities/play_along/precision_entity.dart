final class PrecisionEntity {
  const PrecisionEntity({this.toleranceSeconds = 0.125});

  static const _inTime = 0.03125;
  static const _exact = 0.5;
  static const _almost = 0.4;
  static const _late = 0.2;

  final double toleranceSeconds;

  double credit(double off) => switch (off.abs()) {
    <= _inTime => _exact,
    final off when off <= toleranceSeconds + 1e-6 => _almost,
    _ => _late,
  };
}
