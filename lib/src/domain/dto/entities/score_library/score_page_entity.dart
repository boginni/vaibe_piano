import 'library_score_entity.dart';

class ScorePageEntity {
  const ScorePageEntity({required this.scores, this.next});

  final List<LibraryScoreEntity> scores;

  /// Asks for the page after this one; null on the last.
  final String? next;
}
