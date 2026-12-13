final class MetronomeLevelsEntity {
  const MetronomeLevelsEntity({
    this.accent = 1,
    this.beat = 0.6,
    this.betweenBeats = 0.3,
  }) : assert(
         accent >= 0 &&
             accent <= 1 &&
             beat >= 0 &&
             beat <= 1 &&
             betweenBeats >= 0 &&
             betweenBeats <= 1,
         'A tick is as loud as 0 to 1',
       );

  final double accent;
  final double beat;
  final double betweenBeats;
}
