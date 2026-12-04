// A note as MusicXML writes it, in quarter notes from the start of its bar.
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

  // 1-based within its part.
  final int staff;
  final double onset;
  final double duration;

  // 0..6 = C..B.
  final int step;
  final int octave;
  final int alter;

  // The written note value ('quarter', 'eighth'...), when there is one.
  final String? type;
  final int dots;

  final bool tieStart;
  final bool tieStop;

  // An x notehead.
  final bool cross;

  double get end => onset + duration;

  int get diatonic => octave * 7 + step;

  // The part of it from `from` to `to`, tied on where it was cut.
  MusicXmlNoteModel clipped(double from, double to) {
    final start = onset < from ? from : onset;
    final stop = end > to ? to : end;
    final cut = start != onset || stop != end;
    return MusicXmlNoteModel(
      staff: staff,
      onset: start,
      duration: stop - start,
      step: step,
      octave: octave,
      alter: alter,
      type: cut ? null : type,
      dots: cut ? 0 : dots,
      tieStart: tieStart || end > to,
      tieStop: tieStop || onset < from,
      cross: cross,
    );
  }

  MusicXmlNoteModel shifted({double by = 0, int octaves = 0}) =>
      MusicXmlNoteModel(
        staff: staff,
        onset: onset + by,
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
