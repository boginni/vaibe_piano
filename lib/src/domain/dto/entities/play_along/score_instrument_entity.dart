class ScoreInstrumentEntity {
  const ScoreInstrumentEntity({
    required this.part,
    required this.name,
    this.program,
  });

  final String part;
  final String name;
  final int? program;

  @override
  bool operator ==(Object other) =>
      other is ScoreInstrumentEntity &&
      other.part == part &&
      other.name == name &&
      other.program == program;

  @override
  int get hashCode => Object.hash(part, name, program);
}
