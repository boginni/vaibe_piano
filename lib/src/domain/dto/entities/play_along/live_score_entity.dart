import 'dart:math' as math;

import 'records/note_start_record.dart';

final class LiveScoreEntity {
  const LiveScoreEntity({
    this.totalNotes = 0,
    this.playedNotes = 0,
    this.missed = const {},
    this.wrong = 0,
    this.credit = 0,
    this.from = 0,
    this.whole = false,
    this.speed = 1,
    this.letGoEarly = 0,
    this.unheld = 0,
  });

  /// A wrong note weighs as half a missed one: it is often the same slip.
  static const _wrongWeight = 0.5;

  /// What a note let go at once loses.
  static const _holdWeight = 0.3;

  /// Every note of the run, from where it started to where it stops.
  final int totalNotes;
  final int playedNotes;
  final Set<NoteStartRecord> missed;
  final int wrong;

  /// What those notes are worth added up, each from 0 to 1.
  final double credit;

  /// Where the run started, and whether that is the song's first note.
  final double from;
  final bool whole;

  /// The slowest it has been played at.
  final double speed;

  /// The notes not held for their length, and how much of each was missing
  /// (0 to 1) added up.
  final int letGoEarly;
  final double unheld;

  int get judged => playedNotes + missed.length;

  /// From 0 to 100, over every note of the run, those still to come too: it
  /// grows as they are played, and a perfect run reaches 100 at its last.
  int get score {
    final of = totalNotes + wrong * _wrongWeight;

    return of == 0
        ? 0
        : (100 * math.max(0, credit - _holdWeight * unheld) / of).round();
  }

  LiveScoreEntity hit(double credit) =>
      _copyWith(playedNotes: playedNotes + 1, credit: this.credit + credit);

  LiveScoreEntity miss(Iterable<NoteStartRecord> notes) =>
      _copyWith(missed: {...missed, ...notes});

  LiveScoreEntity letGo(double unheld) =>
      _copyWith(letGoEarly: letGoEarly + 1, unheld: this.unheld + unheld);

  LiveScoreEntity mistake() => _copyWith(wrongNotes: wrong + 1);

  LiveScoreEntity at(double speed) =>
      judged == 0 || speed < this.speed ? _copyWith(speed: speed) : this;

  LiveScoreEntity _copyWith({
    int? playedNotes,
    Set<NoteStartRecord>? missed,
    int? wrongNotes,
    double? credit,
    double? speed,
    int? letGoEarly,
    double? unheld,
  }) => LiveScoreEntity(
    totalNotes: totalNotes,
    playedNotes: playedNotes ?? this.playedNotes,
    missed: missed ?? this.missed,
    wrong: wrongNotes ?? wrong,
    credit: credit ?? this.credit,
    from: from,
    whole: whole,
    speed: speed ?? this.speed,
    letGoEarly: letGoEarly ?? this.letGoEarly,
    unheld: unheld ?? this.unheld,
  );
}
