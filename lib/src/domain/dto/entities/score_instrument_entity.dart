// An instrument of the song: a part with pitches, its name, and the General
// MIDI program (0 to 127) the score asks for, when it says.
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
