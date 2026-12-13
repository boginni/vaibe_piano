// How loud each tick is, from 0 to 1, before the metronome's own volume.
final class MetronomeLevelsEntity {
  const MetronomeLevelsEntity({
    this.accent = 1,
    this.beat = 0.6,
    this.betweenBeats = 0.3,
  });

  final double accent;
  final double beat;
  final double betweenBeats;
}
