import 'dart:typed_data';

import '../../../../domain/dto/entities/song_entity.dart';

// One kind of song file. SongRepositoryImpl picks the format by extension.
abstract interface class SongFormat {
  // Lower case, without the dot.
  List<String> get extensions;

  // Throws when the bytes aren't a song of this format.
  SongEntity read(Uint8List bytes, {required String fileName});
}
