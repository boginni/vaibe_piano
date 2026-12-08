// How a live practice is going: the notes played in time, those gone by
// unplayed (by when they start and their pitch) and the wrong notes struck.
final class LiveScoreEntity {
  const LiveScoreEntity({
    this.inTime = 0,
    this.missed = const {},
    this.wrong = 0,
  });

  final int inTime;
  final Set<(double, int)> missed;
  final int wrong;

  int get judged => inTime + missed.length;

  LiveScoreEntity hit() =>
      LiveScoreEntity(inTime: inTime + 1, missed: missed, wrong: wrong);

  LiveScoreEntity miss(Iterable<(double, int)> notes) => LiveScoreEntity(
    inTime: inTime,
    missed: {...missed, ...notes},
    wrong: wrong,
  );

  LiveScoreEntity mistake() =>
      LiveScoreEntity(inTime: inTime, missed: missed, wrong: wrong + 1);
}
