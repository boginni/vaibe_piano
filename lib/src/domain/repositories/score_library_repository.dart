import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/score_library/library_score_entity.dart';
import '../dto/entities/score_library/score_page_entity.dart';
import '../dto/entities/score_library/score_search_entity.dart';

abstract interface class ScoreLibraryRepository {
  Future<Result<ScorePageEntity>> search(
    ScoreSearchEntity search, {
    String? page,
  });

  Future<Result<String>> download(LibraryScoreEntity score);

  Future<Result<LibraryScoreEntity>> upload(String path);

  Future<Result<void>> remove(String scoreId);
}
