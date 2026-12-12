class MetronomeTempo {
  const MetronomeTempo({
    required this.bpm,
    this.beatsPerBar = 4,
    this.ticksPerBeat = 1,
  });

  final double bpm;
  final int beatsPerBar;
  final int ticksPerBeat;

  int get ticksPerBar => beatsPerBar * ticksPerBeat;

  Duration get tick => Duration(
    microseconds: (Duration.microsecondsPerMinute / (bpm * ticksPerBeat))
        .round(),
  );

  MetronomeTempo copyWith({double? bpm, int? beatsPerBar, int? ticksPerBeat}) =>
      MetronomeTempo(
        bpm: bpm ?? this.bpm,
        beatsPerBar: beatsPerBar ?? this.beatsPerBar,
        ticksPerBeat: ticksPerBeat ?? this.ticksPerBeat,
      );
}
