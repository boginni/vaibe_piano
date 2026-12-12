final class LiveScoreEntity {
  const LiveScoreEntity({
    this.inTime = 0,
    this.missed = const {},
    this.wrong = 0,
    this.credit = 0,
    this.from = 0,
    this.whole = false,
    this.speed = 1,
  });

  // A wrong note weighs as half a missed one: it is often the same slip.
  static const _wrongWeight = 0.5;

  final int inTime;
  final Set<(double, int)> missed;
  final int wrong;

  // The notes in time added up, each from 0 to 1 by how close it came.
  final double credit;

  // Where the run started, and whether that is the song's first note.
  final double from;
  final bool whole;

  // The slowest it has been played at.
  final double speed;

  int get judged => inTime + missed.length;

  // From 0 to 100, over the notes gone by so far.
  int get score {
    final of = judged + wrong * _wrongWeight;
    return of == 0 ? 0 : (100 * credit / of).round();
  }

  LiveScoreEntity hit(double credit) =>
      _with(inTime: inTime + 1, credit: this.credit + credit);

  LiveScoreEntity miss(Iterable<(double, int)> notes) =>
      _with(missed: {...missed, ...notes});

  LiveScoreEntity mistake() => _with(wrong: wrong + 1);

  LiveScoreEntity at(double speed) =>
      judged == 0 || speed < this.speed ? _with(speed: speed) : this;

  LiveScoreEntity _with({
    int? inTime,
    Set<(double, int)>? missed,
    int? wrong,
    double? credit,
    double? speed,
  }) => LiveScoreEntity(
    inTime: inTime ?? this.inTime,
    missed: missed ?? this.missed,
    wrong: wrong ?? this.wrong,
    credit: credit ?? this.credit,
    from: from,
    whole: whole,
    speed: speed ?? this.speed,
  );
}
