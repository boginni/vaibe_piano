/// What the metronome keeps time with.
enum MetronomeSound {
  click,
  woodblock,
  cowbell,
  hiHat,

  /// A kick/snare groove with hi-hats on the eighth notes.
  drumKit(stepsPerBeat: 2);

  const MetronomeSound({this.stepsPerBeat = 1});

  /// How many evenly spaced steps the pattern plays within one beat.
  final int stepsPerBeat;
}
