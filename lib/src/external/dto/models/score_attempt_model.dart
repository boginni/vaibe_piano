import '../../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../../domain/dto/entities/scoring/score_attempt_entity.dart';

class ScoreAttemptModel extends ScoreAttemptEntity {
  const ScoreAttemptModel({
    required super.playedAt,
    required super.score,
    required super.playedNotes,
    required super.missed,
    required super.wrong,
    required super.speed,
    required super.hands,
    required super.firstBar,
    required super.lastBar,
    required super.whole,
    super.letGoEarly,
    super.letGoLate,
  });

  factory ScoreAttemptModel.fromJson(Map<String, dynamic> json) =>
      ScoreAttemptModel(
        playedAt: DateTime.parse(json['played_at'] as String),
        score: json['score'] as int,
        playedNotes: json['in_time'] as int,
        missed: json['missed'] as int,
        wrong: json['wrong'] as int,
        speed: (json['speed'] as num).toDouble(),
        hands:
            PlayAlongHandsEnum.values.asNameMap()[json['hands']] ??
            PlayAlongHandsEnum.both,
        firstBar: json['first_bar'] as int,
        lastBar: json['last_bar'] as int,
        whole: json['whole'] as bool,
        letGoEarly: json['let_go_early'] as int? ?? 0,
        letGoLate: json['let_go_late'] as int? ?? 0,
      );

  static List<ScoreAttemptEntity> listOfSong(
    Map<String, List<Map<String, dynamic>>> attemptsByPath,
    String path,
  ) => [
    for (final json in attemptsByPath[path] ?? const <Map<String, dynamic>>[])
      ScoreAttemptModel.fromJson(json),
  ];

  static Map<String, dynamic> toJson(ScoreAttemptEntity attempt) => {
    'played_at': attempt.playedAt.toIso8601String(),
    'score': attempt.score,
    'in_time': attempt.playedNotes,
    'missed': attempt.missed,
    'wrong': attempt.wrong,
    'speed': attempt.speed,
    'hands': attempt.hands.name,
    'first_bar': attempt.firstBar,
    'last_bar': attempt.lastBar,
    'whole': attempt.whole,
    'let_go_early': attempt.letGoEarly,
    'let_go_late': attempt.letGoLate,
  };
}
