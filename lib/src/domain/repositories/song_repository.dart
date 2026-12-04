import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/song_entity.dart';

abstract interface class SongRepository {
  // The path of the song file chosen, or null when none was. `label` names
  // the files offered.
  Future<Result<String?>> pick({required String label});

  Future<Result<SongEntity>> load(String path);
}
