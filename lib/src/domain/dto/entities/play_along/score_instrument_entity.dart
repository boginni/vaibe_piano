class ScoreInstrumentEntity {
  const ScoreInstrumentEntity({
    required this.part,
    required this.name,
    this.program,
    this.percussion = false,
  });

  final String part;
  final String name;
  final int? program;

  /// A drum part: it sounds on a drum kit and is drawn on no instrument.
  final bool percussion;

  @override
  bool operator ==(Object other) =>
      other is ScoreInstrumentEntity &&
      other.part == part &&
      other.name == name &&
      other.program == program &&
      other.percussion == percussion;

  @override
  int get hashCode => Object.hash(part, name, program, percussion);
}
