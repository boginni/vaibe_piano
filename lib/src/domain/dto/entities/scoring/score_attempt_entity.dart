import '../play_along/play_along_hands_enum.dart';

class ScoreAttemptEntity {
  const ScoreAttemptEntity({
    required this.playedAt,
    required this.score,
    required this.inTime,
    required this.missed,
    required this.wrong,
    required this.speed,
    required this.hands,
    required this.firstBar,
    required this.lastBar,
    required this.whole,
  });

  final DateTime playedAt;
  final int score;
  final int inTime;
  final int missed;
  final int wrong;
  final double speed;
  final PlayAlongHandsEnum hands;
  final int firstBar;
  final int lastBar;

  // Whether the song was played from its first note to its last.
  final bool whole;

  @override
  bool operator ==(Object other) =>
      other is ScoreAttemptEntity &&
      other.playedAt == playedAt &&
      other.score == score &&
      other.inTime == inTime &&
      other.missed == missed &&
      other.wrong == wrong &&
      other.speed == speed &&
      other.hands == hands &&
      other.firstBar == firstBar &&
      other.lastBar == lastBar &&
      other.whole == whole;

  @override
  int get hashCode => Object.hash(
    playedAt,
    score,
    inTime,
    missed,
    wrong,
    speed,
    hands,
    firstBar,
    lastBar,
    whole,
  );
}
