import 'metronome_tempo.dart';

class MetronomeTick {
  const MetronomeTick({required this.beat, this.part = 0, this.left});

  // In the bar, from 0.
  final int beat;

  // In the beat, from 0: what falls between two beats is above 0.
  final int part;

  // While counting in: the beats left before the start, this one too.
  final int? left;

  bool get isBeat => part == 0;

  bool get isDownbeat => isBeat && beat == 0;

  // Those from one place (in) to another (out), in beats from a bar's start.
  static Iterable<MetronomeTick> between(
    MetronomeTempo tempo, {
    required double from,
    required double to,
  }) sync* {
    const eps = 1e-9;
    final perBeat = tempo.ticksPerBeat;
    for (
      var tick = (from * perBeat - eps).ceil();
      tick < (to * perBeat - eps).ceil();
      tick++
    ) {
      final inBar = tick % tempo.ticksPerBar;
      yield MetronomeTick(beat: inBar ~/ perBeat, part: inBar % perBeat);
    }
  }
}
