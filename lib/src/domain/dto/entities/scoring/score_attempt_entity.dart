import '../play_along/play_along_hands_enum.dart';

class ScoreAttemptEntity {
  const ScoreAttemptEntity({
    required this.playedAt,
    required this.score,
    required this.playedNotes,
    required this.missed,
    required this.wrong,
    required this.speed,
    required this.hands,
    required this.firstBar,
    required this.lastBar,
    required this.whole,
    this.letGoEarly = 0,
    this.letGoLate = 0,
  });

  final DateTime playedAt;
  final int score;
  final int playedNotes;
  final int missed;
  final int wrong;
  final double speed;
  final PlayAlongHandsEnum hands;
  final int firstBar;
  final int lastBar;

  /// Whether the song was played from its first note to its last.
  final bool whole;

  /// The notes let go before their written end, and after it.
  final int letGoEarly;
  final int letGoLate;

  /// Whether none of the others does as well: only runs of the whole song
  /// compare, as fast or faster, with the same hands.
  bool isBestOf(Iterable<ScoreAttemptEntity> otherAttempts) =>
      whole &&
      score > 0 &&
      !otherAttempts.any(
        (a) =>
            a.whole && a.hands == hands && a.speed >= speed && a.score >= score,
      );

  @override
  bool operator ==(Object other) =>
      other is ScoreAttemptEntity &&
      other.playedAt == playedAt &&
      other.score == score &&
      other.playedNotes == playedNotes &&
      other.missed == missed &&
      other.wrong == wrong &&
      other.speed == speed &&
      other.hands == hands &&
      other.firstBar == firstBar &&
      other.lastBar == lastBar &&
      other.whole == whole &&
      other.letGoEarly == letGoEarly &&
      other.letGoLate == letGoLate;

  @override
  int get hashCode => Object.hash(
    playedAt,
    score,
    playedNotes,
    missed,
    wrong,
    speed,
    hands,
    firstBar,
    lastBar,
    whole,
    letGoEarly,
    letGoLate,
  );
}
