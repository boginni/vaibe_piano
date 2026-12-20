class MusicXmlNoteModel {
  const MusicXmlNoteModel({
    required this.staff,
    required this.onset,
    required this.duration,
    required this.step,
    required this.octave,
    required this.alter,
    this.type,
    this.dots = 0,
    this.tieStart = false,
    this.tieStop = false,
    this.cross = false,
  });

  final int staff;
  final double onset;
  final double duration;

  final int step;
  final int octave;
  final int alter;

  final String? type;
  final int dots;

  final bool tieStart;
  final bool tieStop;

  final bool cross;

  double get end => onset + duration;

  int get diatonic => octave * 7 + step;

  MusicXmlNoteModel clipped(double clipStart, double clipEnd) {
    final start = onset < clipStart ? clipStart : onset;
    final stop = end > clipEnd ? clipEnd : end;
    final isCut = start != onset || stop != end;

    return MusicXmlNoteModel(
      staff: staff,
      onset: start,
      duration: stop - start,
      step: step,
      octave: octave,
      alter: alter,
      type: isCut ? null : type,
      dots: isCut ? 0 : dots,
      tieStart: tieStart || end > clipEnd,
      tieStop: tieStop || onset < clipStart,
      cross: cross,
    );
  }

  MusicXmlNoteModel shifted({double quarters = 0, int octaves = 0}) =>
      MusicXmlNoteModel(
        staff: staff,
        onset: onset + quarters,
        duration: duration,
        step: step,
        octave: octave + octaves,
        alter: alter,
        type: type,
        dots: dots,
        tieStart: tieStart,
        tieStop: tieStop,
        cross: cross,
      );
}
