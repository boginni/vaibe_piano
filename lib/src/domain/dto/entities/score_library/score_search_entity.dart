import 'score_shelf_enum.dart';

class ScoreSearchEntity {
  const ScoreSearchEntity({
    this.shelf = ScoreShelfEnum.catalog,
    this.text = '',
  });

  final ScoreShelfEnum shelf;
  final String text;
}
