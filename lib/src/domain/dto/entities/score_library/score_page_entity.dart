import 'library_score_entity.dart';

class ScorePageEntity {
  const ScorePageEntity({required this.scores, this.next});

  final List<LibraryScoreEntity> scores;

  final String? next;
}
