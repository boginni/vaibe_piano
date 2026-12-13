import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/score_library/library_score_entity.dart';
import '../dto/entities/score_library/score_page_entity.dart';
import '../dto/entities/score_library/score_search_entity.dart';

abstract interface class ScoreLibraryRepository {
  Future<Result<ScorePageEntity>> search(
    ScoreSearchEntity search, {
    String? page,
  });

  /// The path of the file on this computer, downloaded unless it already was;
  /// opened from there as any song is.
  Future<Result<String>> download(LibraryScoreEntity score);

  /// Onto the player's own shelf, seen by nobody else.
  Future<Result<LibraryScoreEntity>> upload(String path);

  /// From the player's own shelf; the file on this computer stays.
  Future<Result<void>> remove(String scoreId);
}
