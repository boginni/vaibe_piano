import 'let_go_enum.dart';
import 'note_hold_entity.dart';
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
    this.letGoLate = 0,
    this.letGoInTime = 0,
    this.heldShares = 0,
  });

  /// A wrong note weighs as half a missed one: it is often the same slip.
  static const _wrongWeight = 0.5;

  /// What holding a note for its length adds to its press, and what letting go
  /// of it in time does.
  static const _holdWeight = 0.25;
  static const _letGoWeight = 0.25;

  /// Every note of the run, from where it started to where it stops.
  final int totalNotes;
  final int playedNotes;
  final Set<NoteStartRecord> missed;
  final int wrong;

  /// What their presses are worth added up.
  final double credit;

  /// Where the run started, and whether that is the song's first note.
  final double from;
  final bool whole;

  /// The slowest it has been played at.
  final double speed;

  /// The notes let go before their end, after it, and in time.
  final int letGoEarly;
  final int letGoLate;
  final int letGoInTime;

  /// How much of its length each note was held for (0 to 1), added up.
  final double heldShares;

  int get judged => playedNotes + missed.length;

  /// From 0 to 100, over every note of the run, those still to come too: it
  /// grows as they are played, and a perfect run reaches 100 at its last.
  int get score {
    final of = totalNotes + wrong * _wrongWeight;

    final worth =
        credit + _holdWeight * heldShares + _letGoWeight * letGoInTime;

    return of == 0 ? 0 : (100 * worth / of).round();
  }

  LiveScoreEntity hit(double credit) =>
      _copyWith(playedNotes: playedNotes + 1, credit: this.credit + credit);

  LiveScoreEntity miss(Iterable<NoteStartRecord> notes) =>
      _copyWith(missed: {...missed, ...notes});

  LiveScoreEntity held(NoteHoldEntity hold) => _copyWith(
    letGoEarly: letGoEarly + (hold.letGo == LetGoEnum.early ? 1 : 0),
    letGoLate: letGoLate + (hold.letGo == LetGoEnum.late ? 1 : 0),
    letGoInTime: letGoInTime + (hold.letGo == LetGoEnum.inTime ? 1 : 0),
    heldShares: heldShares + hold.heldShare,
  );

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
    int? letGoLate,
    int? letGoInTime,
    double? heldShares,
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
    letGoLate: letGoLate ?? this.letGoLate,
    letGoInTime: letGoInTime ?? this.letGoInTime,
    heldShares: heldShares ?? this.heldShares,
  );
}
